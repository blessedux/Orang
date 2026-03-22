import Foundation

enum AgentBridgeError: Error {
    case badURL
    case http(Int, String?)
    case decode
}

struct AgentBridgeClient: Sendable {
    var baseURL: String
    var timeoutSeconds: TimeInterval

    init(baseURL: String = OrangSettings.agentBaseURL, timeoutSeconds: TimeInterval = 90) {
        self.baseURL = baseURL
        self.timeoutSeconds = timeoutSeconds
    }

    func turn(userText: String, context: [String: String] = [:]) async throws -> TurnResponse {
        guard let url = URL(string: baseURL.trimmingCharacters(in: .CharacterSet.whitespacesAndNewlines))?
            .appendingPathComponent("turn")
        else { throw AgentBridgeError.badURL }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = timeoutSeconds
        let body: [String: Any] = ["userText": userText, "context": context]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse else {
            throw AgentBridgeError.http(-1, nil)
        }
        guard (200 ..< 300).contains(http.statusCode) else {
            let msg = String(data: data, encoding: .utf8)
            throw AgentBridgeError.http(http.statusCode, msg)
        }
        let dec = JSONDecoder()
        dec.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try dec.decode(TurnResponse.self, from: data)
        } catch {
            OrangLogger.error("Agent decode: \(error.localizedDescription)")
            throw AgentBridgeError.decode
        }
    }

    func health() async -> Bool {
        guard let url = URL(string: baseURL)?.appendingPathComponent("health") else { return false }
        var req = URLRequest(url: url)
        req.timeoutInterval = 3
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else { return false }
            let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            return obj?["ok"] as? Bool == true
        } catch {
            return false
        }
    }
}
