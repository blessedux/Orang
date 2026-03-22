import Foundation
import SwiftUI

@MainActor
final class OrangSession: ObservableObject {
    static let shared = OrangSession()

    @Published var animState: OrangAnimState = .idle
    @Published var caption: String = ""
    @Published var showOnboarding: Bool = !OrangSettings.onboardingComplete

    let voice = VoiceService()
    let tts = TTSService()
    let workspace = WorkspaceObserver()

    private let executor = ActionExecutor()
    private var greetingTask: Task<Void, Never>?

    private init() {}

    func onAppear() {
        if OrangSettings.passiveContextEnabled {
            workspace.start()
        }
        scheduleGreetings()
    }

    func completeOnboarding(chill: Bool) {
        OrangSettings.personalityChill = chill
        OrangSettings.onboardingComplete = true
        showOnboarding = false
        tts.speak(chill ? "Hey, I'm Orang. Nice to meet you." : "Orang here — ready when you are!")
    }

    func togglePassiveContext(_ on: Bool) {
        OrangSettings.passiveContextEnabled = on
        if on { workspace.start() } else { workspace.stop() }
    }

    func scheduleGreetings() {
        greetingTask?.cancel()
        greetingTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                let mins = OrangSettings.greetingFrequencyMinutes
                try? await Task.sleep(nanoseconds: UInt64(max(mins, 5)) * 60 * 1_000_000_000)
                await MainActor.run {
                    guard OrangSettings.onboardingComplete else { return }
                    self.caption = OrangSettings.personalityChill ? "…" : "Need anything?"
                    self.animState = .walking
                }
                try? await Task.sleep(nanoseconds: 4 * 1_000_000_000)
                await MainActor.run {
                    self.animState = .idle
                    self.caption = ""
                }
            }
        }
    }

    func handleVoiceCommand(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        animState = .listening
        var response: TurnResponse

        if OrangSettings.useElizaAgent {
            let client = AgentBridgeClient()
            if await client.health() {
                do {
                    var ctx: [String: String] = [:]
                    if OrangSettings.passiveContextEnabled, let app = workspace.frontmostAppName {
                        ctx["frontmostApp"] = app
                    }
                    response = try await client.turn(userText: trimmed, context: ctx)
                } catch {
                    OrangLogger.error("Eliza turn failed: \(error.localizedDescription)")
                    response = HardcodedCommandParser.parse(trimmed)
                }
            } else {
                response = HardcodedCommandParser.parse(trimmed)
            }
        } else {
            response = HardcodedCommandParser.parse(trimmed)
        }

        animState = .speaking
        tts.speak(response.assistantText)

        let extra = await executor.execute(response.actions)
        if !extra.isEmpty, extra != response.assistantText {
            tts.speak(extra)
        }

        try? await Task.sleep(nanoseconds: 500_000_000)
        animState = OrangSettings.personalityChill ? .idle : .walking
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        if animState == .walking { animState = .idle }
    }
}
