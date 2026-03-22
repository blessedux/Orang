import Foundation

enum HardcodedCommandParser {
    static func parse(_ utterance: String) -> TurnResponse {
        let t = utterance.lowercased()

        if t.contains("download") {
            return TurnResponse(
                schemaVersion: 1,
                traceId: nil,
                assistantText: "Opening your Downloads folder.",
                actions: [.openPath("~/Downloads", requiresConfirmation: false)]
            )
        }

        if let app = matchOpenApp(t) {
            return TurnResponse(
                schemaVersion: 1,
                traceId: nil,
                assistantText: "Opening \(app).",
                actions: [.openApp(app, requiresConfirmation: false)]
            )
        }

        if t.contains("timer") || t.contains("remind me") {
            if let sec = extractSeconds(t) {
                return TurnResponse(
                    schemaVersion: 1,
                    traceId: nil,
                    assistantText: "Starting a \(sec) second timer.",
                    actions: [.setTimer(seconds: sec, label: "Orang", requiresConfirmation: false)]
                )
            }
        }

        return TurnResponse(
            schemaVersion: 1,
            traceId: nil,
            assistantText: OrangSettings.personalityChill
                ? "I'm not sure I understood that yet. Try asking to open Downloads or an app."
                : "Didn't catch that — try: open my downloads, or open Safari.",
            actions: [.noop]
        )
    }

    private static func matchOpenApp(_ t: String) -> String? {
        let needles = ["open ", "launch ", "start "]
        for n in needles {
            guard let r = t.range(of: n) else { continue }
            let rest = String(t[r.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
            guard !rest.isEmpty else { continue }
            if rest.count > 40 { continue }
            let drop = rest.replacingOccurrences(of: " app", with: "").trimmingCharacters(in: .whitespaces)
            return drop.prefix(1).uppercased() + drop.dropFirst()
        }
        return nil
    }

    private static func extractSeconds(_ t: String) -> Int? {
        let pattern = #"(\d+)\s*(second|seconds|sec|minute|minutes|min)\b"#
        guard let re = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(t.startIndex..<t.endIndex, in: t)
        guard let m = re.firstMatch(in: t, range: range), m.numberOfRanges >= 3,
              let numR = Range(m.range(at: 1), in: t),
              let unitR = Range(m.range(at: 2), in: t),
              let n = Int(t[numR])
        else { return nil }
        let unit = String(t[unitR])
        if unit.hasPrefix("min") {
            return min(n * 60, 86_400)
        }
        return min(n, 86_400)
    }
}
