import Foundation

enum OrangSettings {
    private static let d = UserDefaults.standard

    private enum Key: String {
        case onboardingComplete
        case personalityChill
        case greetingFrequencyMinutes
        case useElizaAgent
        case passiveContextEnabled
        case agentBaseURL
    }

    static var onboardingComplete: Bool {
        get { d.bool(forKey: Key.onboardingComplete.rawValue) }
        set { d.set(newValue, forKey: Key.onboardingComplete.rawValue) }
    }

    /// true = Chill, false = Active
    static var personalityChill: Bool {
        get {
            if d.object(forKey: Key.personalityChill.rawValue) == nil { return true }
            return d.bool(forKey: Key.personalityChill.rawValue)
        }
        set { d.set(newValue, forKey: Key.personalityChill.rawValue) }
    }

    static var greetingFrequencyMinutes: Int {
        get {
            let v = d.integer(forKey: Key.greetingFrequencyMinutes.rawValue)
            return v > 0 ? v : 12
        }
        set { d.set(newValue, forKey: Key.greetingFrequencyMinutes.rawValue) }
    }

    static var useElizaAgent: Bool {
        get { d.object(forKey: Key.useElizaAgent.rawValue) == nil ? true : d.bool(forKey: Key.useElizaAgent.rawValue) }
        set { d.set(newValue, forKey: Key.useElizaAgent.rawValue) }
    }

    static var passiveContextEnabled: Bool {
        get { d.bool(forKey: Key.passiveContextEnabled.rawValue) }
        set { d.set(newValue, forKey: Key.passiveContextEnabled.rawValue) }
    }

    static var agentBaseURL: String {
        get {
            let s = d.string(forKey: Key.agentBaseURL.rawValue) ?? ""
            return s.isEmpty ? "http://127.0.0.1:8765" : s
        }
        set { d.set(newValue, forKey: Key.agentBaseURL.rawValue) }
    }
}
