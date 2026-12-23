import Foundation

enum ResultKind { case success, failure, missingTunnel, unreadable }
enum Transition { case unchanged, incident, recovered }

struct Policy {
    private(set) var failures = 0
    private(set) var incident = false
    private(set) var ready = false
    private var previous: ResultKind?
    private var recoveryStart: TimeInterval?

    mutating func sample(_ value: ResultKind, at time: TimeInterval) -> Transition {
        defer { previous = value }
        if value == .success {
            failures = 0
            if incident {
                if recoveryStart == nil { recoveryStart = time }
                if time - (recoveryStart ?? time) < 30 { return .unchanged }
                incident = false
                ready = true
                recoveryStart = nil
                return .recovered
            }
            ready = true
            return .unchanged
        }
        ready = false
        recoveryStart = nil
        failures = previous == value ? failures + 1 : 1
        if !incident && (value == .missingTunnel || failures >= 2) {
            incident = true
            return .incident
        }
        return .unchanged
    }

    var recovering: Bool { recoveryStart != nil }
    var delay: Int { incident ? 5 : (failures > 0 ? 1 : 15) }
    var actionable: Bool { incident && !recovering }
}

struct ExitPlan {
    enum Step: Equatable { case quit, force, verify, done }
    static func step(_ n: Int, enabled: Bool, matching: Bool, unhealthy: Bool) -> Step {
        guard enabled, matching, unhealthy else { return .done }
        switch n {
        case 0, 3: return .quit
        case 1, 4: return .force
        case 2: return .verify
        default: return .done
        }
    }
}

func parseRoute(_ table: String) -> String? {
    for line in table.split(separator: "\n") {
        let parts = line.split(whereSeparator: { $0.isWhitespace })
        if parts.count >= 4 && parts[0] == "default" && !parts[2].contains("I") {
            return String(parts[3])
        }
    }
    return nil
}
