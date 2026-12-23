import AppKit
import UserNotifications
import SwiftUI

enum Probe {
    static func tool(_ path: String, _ args: [String]) -> String? {
        let p = Process(), pipe = Pipe()
        p.executableURL = URL(fileURLWithPath:path)
        p.arguments = args
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        do { try p.run() } catch { return nil }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        let text = String(decoding:data,as:UTF8.self)
        if path == "/sbin/ifconfig" && text.contains("VPN: Shadowrocket") { return text }
        return p.terminationStatus == 0 ? text : nil
    }
    static func route() -> ResultKind {
        guard let table = tool("/usr/sbin/netstat",["-rn","-f","inet"]) else { return .unreadable }
        guard let name = parseRoute(table), name.hasPrefix("utun") else { return .missingTunnel }
        guard let text = tool("/sbin/ifconfig",["-v",name]) else { return .unreadable }
        return text.contains("VPN: Shadowrocket") ? .success : .missingTunnel
    }
    static func https() async -> (ResultKind,String) {
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false
        config.urlCredentialStorage = nil
        config.timeoutIntervalForResource = 5
        let client = URLSession(configuration:config, delegate:NoRedirect(), delegateQueue:nil)
        defer { client.invalidateAndCancel() }
        var req = URLRequest(url:URL(string:"https://claude.ai/")!,timeoutInterval:3)
        req.httpMethod = "HEAD"
        do {
            let (_,response) = try await client.data(for:req)
            guard let http = response as? HTTPURLResponse else { return (.failure,"响应异常") }
            return (.success,"HTTP " + String(http.statusCode))
        } catch {
            let code = (error as NSError).code
            return (.failure,[-1001:"请求超时",-1009:"网络离线",-1003:"找不到主机",-1006:"DNS 查询失败",-1200:"TLS 失败"][code] ?? "连接错误 " + String(code))
        }
    }
}
final class NoRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}

@MainActor final class Monitor: ObservableObject {
    @Published var policy = Policy()
    @Published var detail = "尚未启动"
    @Published var running = false
    @Published var armed = false
    @Published var history: [String] = []
    static let claudeID = "com.anthropic.claudefordesktop"
    static func accepts(_ id:String?, _ path:String?) -> Bool {
        guard id == claudeID, let path = path else { return false }
        return path == "/Applications/Claude.app" || path == NSHomeDirectory()+"/Applications/Claude.app"
    }
    var installed: Bool {
        ["/Applications/Claude.app", NSHomeDirectory()+"/Applications/Claude.app"].contains {
            Self.accepts(Bundle(path:$0)?.bundleIdentifier, URL(fileURLWithPath:$0).resolvingSymlinksInPath().path)
        }
    }
    @Published var alive = false
    @Published var message = ""
    @Published var tunnel = false
    @Published var count = 0
    private let defaults: UserDefaults
    var conflict: Bool {
        FileManager.default.fileExists(atPath:NSHomeDirectory()+"/Library/LaunchAgents/local.claudeguard.monitor.plist")
    }
    private var generation = UUID()
    private var actionToken = UUID()
    private var work: Task<Void,Never>?
    private var attempted = Set<String>()
    private var attemptCount = 0
    private var lastTick = Date()
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        history = defaults.stringArray(forKey:"events") ?? []
        defaults.removeObject(forKey:"target")
        count = defaults.integer(forKey:"incidents")
        tunnel = defaults.bool(forKey:"tunnel")
        if defaults.bool(forKey:"monitoring") { start() }
    }
    func append(_ text:String) {
        let f = DateFormatter()
        f.dateFormat = "MM/dd HH:mm:ss"
        history.insert(f.string(from:Date())+"  "+text,at:0)
        history = Array(history.prefix(50))
        defaults.set(history,forKey:"events")
    }
    func notify(_ text:String) {
        let content = UNMutableNotificationContent()
        content.title = "PingAnt"
        content.body = text
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier:UUID().uuidString,content:content,trigger:nil)) { _ in }
    }
    func targets() -> [NSRunningApplication] {
        return NSRunningApplication.runningApplications(withBundleIdentifier:Self.claudeID).filter {
            !$0.isTerminated && $0.activationPolicy == .regular &&
            Self.accepts($0.bundleIdentifier, $0.bundleURL?.resolvingSymlinksInPath().path)
        }
    }
    func cancelActions() {
        actionToken = UUID()
        attempted.removeAll()
        attemptCount = 0
    }
    func disarm() { armed = false; cancelActions() }
    func stop() {
        disarm()
        generation = UUID()
        work?.cancel()
        work = nil
        running = false
        policy = Policy()
        detail = "保护已停止"
        defaults.set(false,forKey:"monitoring")
    }
    func start() {
        guard !running else { return }
        running = true
        policy = Policy()
        lastTick = Date()
        detail = "检查中…"
        defaults.set(true,forKey:"monitoring")
        let token = generation
        work = Task { [weak self] in
            var due = Date.distantPast
            while !Task.isCancelled, let self, token == self.generation {
                let now = Date()
                if now.timeIntervalSince(self.lastTick) > 12 {
                    self.cancelActions()
                    self.policy = Policy()
                    self.detail = "唤醒后重新检查"
                    due = .distantPast
                }
                self.lastTick = now
                self.alive = !self.targets().isEmpty
                if self.armed && self.conflict { self.disarm(); self.append("检测到其他监控启动项，已切换为仅提醒") }
                let route = self.tunnel ? await Task.detached { Probe.route() }.value : .success
                guard token == self.generation else { return }
                if route != .success {
                    self.apply(route,route == .missingTunnel ? "未检测到 Shadowrocket 默认路由" : "无法读取路由")
                    due = .distantPast
                } else if Date() >= due {
                    let response = await Probe.https()
                    guard token == self.generation else { return }
                    if Date().timeIntervalSince(now) > 10 { continue }
                    self.apply(response.0,response.1)
                    due = Date().addingTimeInterval(Double(self.policy.delay))
                }
                self.protect()
                try? await Task.sleep(nanoseconds:1_000_000_000)
            }
        }
    }
    func apply(_ result:ResultKind,_ reason:String) {
        detail = reason
        let transition = policy.sample(result,at:ProcessInfo.processInfo.systemUptime)
        if result == .success { cancelActions() }
        switch transition {
        case .incident:
            count += 1
            defaults.set(count,forKey:"incidents")
            append(reason)
            notify(reason)
        case .recovered:
            append("连接已恢复，未自动打开 Claude")
            notify("连接已稳定 30 秒")
        default: break
        }
    }
    func arm() {
        guard running, policy.ready, !conflict, installed else { return }
        armed = true
        append("自动退出已开启")
    }
    func protect() {
        guard armed, policy.actionable else { return }
        for app in targets() {
            let key = String(app.processIdentifier) + String(describing:app.launchDate)
            guard attempted.insert(key).inserted else { continue }
            guard attemptCount < 3 else { disarm(); append("重复启动过多，转为仅提醒"); notify("请手动检查应用");return }
            attemptCount += 1
            let token = actionToken
            Task { await handle(app,token) }
        }
    }
    func handle(_ app:NSRunningApplication,_ token:UUID) async {
        let launch = app.launchDate
        for n in 0...5 {
            guard token == actionToken, running, armed, !conflict, policy.actionable else { return }
            let matches = !app.isTerminated && app.launchDate == launch && targets().contains { $0.isEqual(app) }
            guard matches else { append(app.isTerminated ? "已确认退出" : "目标已变化，停止操作");return }
            switch ExitPlan.step(n,enabled:armed,matching:matches,unhealthy:policy.actionable) {
            case .quit: append(app.terminate() ? "已请求退出" : "退出请求被拒绝")
            case .force: append(app.forceTerminate() ? "已请求强制退出" : "强制退出请求被拒绝")
            case .verify: append("仍在运行，5 秒后重试")
            case .done: append("退出未确认，请手动检查");notify("退出未确认，请手动检查");return
            }
            try? await Task.sleep(nanoseconds:n == 2 ? 5_000_000_000 : 2_000_000_000)
        }
    }
}
