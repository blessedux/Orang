import AppKit
import SwiftUI

struct OrangMenuView: View {
    @ObservedObject var session: OrangSession
    @State private var useEliza = OrangSettings.useElizaAgent
    @State private var passive = OrangSettings.passiveContextEnabled
    @State private var agentURL = OrangSettings.agentBaseURL

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle("Use Eliza agent (localhost)", isOn: $useEliza)
                .onChange(of: useEliza) {
                    OrangSettings.useElizaAgent = $0
                }
            TextField("Agent base URL", text: $agentURL)
                .textFieldStyle(.roundedBorder)
                .onSubmit { OrangSettings.agentBaseURL = agentURL }
                .onChange(of: agentURL) { OrangSettings.agentBaseURL = agentURL }
            Toggle("Passive app context (frontmost app)", isOn: $passive)
                .onChange(of: passive) {
                    session.togglePassiveContext($0)
                }
            Divider()
            Button("Open onboarding again") {
                OrangSettings.onboardingComplete = false
                session.showOnboarding = true
            }
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding()
        .frame(minWidth: 280)
    }
}
