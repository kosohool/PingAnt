import SwiftUI
import AppKit
import ServiceManagement
import UserNotifications


func asset(_ name: String) -> NSImage {
    let url = Bundle.main.url(forResource:name,withExtension:"png") ?? URL(fileURLWithPath:"assets/"+name+".png")
    guard let image = NSImage(contentsOf:url) else {return NSImage(systemSymbolName:"antenna.radiowaves.left.and.right",accessibilityDescription:nil)!}
    if name.hasSuffix("Template") {
        image.isTemplate = true
        image.size = NSSize(width:18,height:18)
    }
    return image
}

@main struct PingAnt: App {
    @StateObject var model = Monitor()
    var body: some Scene {
        MenuBarExtra {
            Panel(m:model)
        } label: {
            if model.policy.incident {
                Image(systemName:"exclamationmark.triangle.fill")
            } else {
                Image(nsImage:asset("PingAntTemplate"))
            }
        }.menuBarExtraStyle(.window)
    }
}

struct Panel: View {
    @ObservedObject var m: Monitor
    @State var settings = false
    @State var logs = false
    @State var confirm = false
    @State var login = SMAppService.mainApp.status == .enabled
    var status:String {
        if !m.running { return "Claude 保护未开启" }
        if m.policy.recovering { return "恢复观察中" }
        if m.policy.incident { return "连接异常" }
        if m.policy.ready { return "claude.ai 可达" }
        return m.policy.failures > 0 ? "正在复查" : "正在检查"
    }
    var body: some View {
        VStack(spacing:14) {
            HStack {
                Image(nsImage:asset("PingAnt")).resizable().frame(width:28,height:28)
                Text("PingAnt").font(.title3.bold())
                Spacer()
                Button { settings.toggle(); logs=false } label: {
                    Image(systemName:settings ? "chevron.left" : "gearshape")
                }.help("设置")
                Button { NSApp.terminate(nil) } label:{ Image(systemName:"power") }.help("退出 PingAnt")
            }.buttonStyle(.plain)
            if settings {
                Toggle("登录时启动 PingAnt",isOn: Binding(get:{login},set:{ value in
                    do {
                        if value { try SMAppService.mainApp.register() }
                        else { try SMAppService.mainApp.unregister() }
                        m.message = SMAppService.mainApp.status == .requiresApproval ? "请在系统设置的登录项中批准" : ""
                    } catch { m.message = "登录项设置失败，请检查系统设置" }
                    login = SMAppService.mainApp.status == .enabled
                }))
                Toggle("要求 Shadowrocket 默认路由",isOn:Binding(get:{m.tunnel},set:{value in
                    m.tunnel=value
                    UserDefaults.standard.set(value,forKey:"tunnel")
                })).disabled(m.running)
                Text("停止保护后可修改。启用后，IPv4 默认路由离开指定隧道将触发异常。").font(.caption).foregroundStyle(.secondary)
                Text("每次启动仅提醒。自动退出需手动开启。恢复后不会重启应用。").font(.caption)
                Button("返回"){settings=false}
            } else if logs {
                HStack { Text("最近 50 条记录").bold(); Spacer(); Button("返回"){logs=false} }
                ScrollView {
                    VStack(alignment:.leading,spacing:9) {
                        if m.history.isEmpty { Text("暂无记录") }
                        ForEach(Array(m.history.enumerated()),id: \.offset) { item in
                            Text(item.element).font(.caption.monospacedDigit())
                        }
                    }.frame(maxWidth:.infinity,alignment:.leading)
                }.frame(height:210)
                Button("清空记录和计数") {
                    m.history=[];m.count=0
                    for key in ["events","incidents"] {UserDefaults.standard.removeObject(forKey:key)}
                }
            } else {
                VStack(spacing:6) {
                    Image(systemName:m.policy.incident ? "exclamationmark.triangle.fill" : (m.policy.ready ? "checkmark.circle.fill" : "waveform.path.ecg"))
                        .font(.system(size:36)).foregroundColor(m.policy.incident ? .orange : .teal)
                    Text(status).font(.title2.bold())
                    Text(m.detail+" · "+(m.armed ? "自动退出" : "仅提醒")).font(.caption).foregroundStyle(.secondary)
                }.padding(.vertical,5)
                VStack(spacing:11) {
                    HStack {
                        Text("Claude Desktop")
                        Spacer()
                        Text(!m.installed ? "未检测到安装" : (!m.running ? "已安装" : (m.alive ? "运行中" : "未运行"))).foregroundStyle(.secondary)
                    }
                    Divider()
                    HStack { Text("网络异常时退出 Claude"); Spacer(); Toggle("网络异常时退出 Claude",isOn:Binding(get:{m.armed},set:{v in
                        if v {confirm=true} else {m.disarm()}
                    })).labelsHidden() }.disabled(!m.armed && (!m.policy.ready || !m.installed || m.conflict))
                    if m.conflict {
                        Text("检测到 ClaudeGuard 启动项，仅允许提醒。").font(.caption).foregroundStyle(.orange)
                    }
                }.padding(12).background(.background.opacity(0.6),in:RoundedRectangle(cornerRadius:12))
                Button {logs=true} label:{
                    HStack{Text("Claude 保护记录"); Spacer();Text("累计异常 "+String(m.count)+" 次  ›").foregroundStyle(.secondary)}
                }.buttonStyle(.plain)
                if !m.running {
                    Text("启动后向 claude.ai 发送无账号的 HTTPS 探测。仅检测连接，不会阻断流量。").font(.caption).foregroundStyle(.secondary)
                }
                Button {
                    if m.running {m.stop();m.append("已停止保护")}
                    else {
                        m.start(); m.append("已开启监控，仅提醒")
                        UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound]) { ok,_ in
                            if !ok { Task { @MainActor in m.message="系统通知未授权，请查看菜单栏记录" } }
                        }
                    }
                } label:{Text(m.running ? "停止保护" : "开启保护").frame(maxWidth:.infinity)}
                .buttonStyle(.borderedProminent).controlSize(.large).tint(.teal)
            }
            if !m.message.isEmpty { Text(m.message).font(.caption).foregroundStyle(.orange) }
        }.toggleStyle(.switch).padding(18).frame(width:338)
        .alert("允许退出 Claude Desktop？",isPresented:$confirm){
            Button("取消",role:.cancel){}
            Button("允许强制退出",role:.destructive){m.arm()}
        } message:{Text("触发异常后尝试退出，2 秒后可能强退，未保存内容可能丢失。探测地址始终为 claude.ai。")}
    }
}
