import Foundation

struct TurnResponse: Decodable, Sendable {
    let schemaVersion: Int
    let traceId: String?
    let assistantText: String
    let actions: [OrangAction]
}

private struct RawAction: Decodable {
    let type: String
    let path: String?
    let appName: String?
    let seconds: Int?
    let label: String?
    let message: String?
    let requiresConfirmation: Bool?
}

enum OrangAction: Decodable, Sendable {
    case noop
    case openPath(String, requiresConfirmation: Bool?)
    case openApp(String, requiresConfirmation: Bool?)
    case setTimer(seconds: Int, label: String?, requiresConfirmation: Bool?)
    case askConfirm(String)

    init(from decoder: Decoder) throws {
        let raw = try RawAction(from: decoder)
        switch raw.type {
        case "noop":
            self = .noop
        case "open_path":
            guard let p = raw.path, !p.isEmpty else {
                self = .noop
                return
            }
            self = .openPath(p, requiresConfirmation: raw.requiresConfirmation)
        case "open_app":
            guard let n = raw.appName, !n.isEmpty else {
                self = .noop
                return
            }
            self = .openApp(n, requiresConfirmation: raw.requiresConfirmation)
        case "set_timer":
            guard let s = raw.seconds, s > 0 else {
                self = .noop
                return
            }
            self = .setTimer(seconds: s, label: raw.label, requiresConfirmation: raw.requiresConfirmation)
        case "ask_confirm":
            self = .askConfirm(raw.message ?? "Confirm?")
        default:
            self = .noop
        }
    }
}
