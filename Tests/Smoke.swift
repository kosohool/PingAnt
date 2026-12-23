import Foundation
@main struct Smoke {
    @MainActor static func main() {
        // Use an isolated defaults domain when running this integration test.
        let suite = "test." + UUID().uuidString
        let defaults = UserDefaults(suiteName:suite)!
        defer { defaults.removePersistentDomain(forName:suite) }
        defaults.set("/Applications/Other.app",forKey:"target")
        let m = Monitor(defaults:defaults)
        precondition(!m.armed && !m.running)
        precondition(defaults.object(forKey:"target") == nil)
        precondition(Monitor.accepts("com.anthropic.claudefordesktop","/Applications/Claude.app"))
        precondition(!Monitor.accepts("other","/Applications/Claude.app"))
        precondition(!Monitor.accepts(Monitor.claudeID,"/Applications/Other.app"))
        precondition(!Monitor.accepts(nil,nil))
        print("PASS: Claude only, legacy preferences ignored")
        m.apply(.failure,"A")
        precondition(!m.policy.incident)
        m.apply(.success,"B")
        precondition(m.policy.ready)
        m.stop()
        precondition(!m.running && !m.armed && !m.policy.ready)
        print("PASS: default state, single timeout, recovery, stop")
    }
}
