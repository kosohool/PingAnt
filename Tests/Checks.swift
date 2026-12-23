import Foundation
@main struct Checks {
    static func main() {
        var p = Policy()
        func check(_ r: ResultKind, _ t: Double, _ e: Transition = .unchanged) {
            precondition(p.sample(r, at:t) == e)
        }
        check(.success,0)
        check(.failure,1)
        precondition(!p.incident && p.delay == 1)
        check(.success,3)
        for i in 1...191 { check(.failure,Double(4+i),i == 2 ? .incident : .unchanged) }
        precondition(p.failures == 191 && p.actionable)
        check(.success,200)
        precondition(p.recovering && !p.actionable)
        check(.failure,229)
        check(.success,230)
        check(.success,259)
        check(.success,260,.recovered)
        check(.missingTunnel,261,.incident)
        p = Policy()
        check(.unreadable,0)
        check(.unreadable,2,.incident)
        precondition(parseRoute("default x UGScIg en0\ndefault link#23 UCSg utun4") == "utun4")
        precondition(parseRoute("") == nil)
        for n in 0...5 {
            let expected: [ExitPlan.Step] = [.quit,.force,.verify,.quit,.force,.done]
            for flag in 0..<8 {
                precondition(ExitPlan.step(n,enabled:flag&1>0,matching:flag&2>0,unhealthy:flag&4>0) == (flag == 7 ? expected[n] : .done))
            }
        }
        print("PASS: incident replay, recovery, routing and 48 exit decisions")
    }
}
