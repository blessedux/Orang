import AVFoundation
import SwiftUI

struct OnboardingView: View {
    @ObservedObject var session: OrangSession
    @State private var step = 0
    @State private var micGranted = false
    @State private var speechGranted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Welcome to Orang")
                .font(.title2.bold())
            if step == 0 {
                Text("Orang needs the microphone for voice commands.")
                Button("Allow microphone") {
                    Task {
                        let ok = await requestMic()
                        await MainActor.run {
                            micGranted = ok
                            if ok { step = 1 }
                        }
                    }
                }
                .keyboardShortcut(.defaultAction)
            } else if step == 1 {
                Text("Speech recognition runs on device.")
                Button("Allow speech recognition") {
                    Task {
                        let ok = await session.voice.requestAuthorization()
                        await MainActor.run {
                            speechGranted = ok
                            if ok { step = 2 }
                        }
                    }
                }
            } else {
                Text("Pick a vibe for greetings and pacing.")
                HStack {
                    Button("Chill") {
                        session.completeOnboarding(chill: true)
                    }
                    Button("Active") {
                        session.completeOnboarding(chill: false)
                    }
                }
            }
            if step >= 1 && !speechGranted && step < 2 {
                Text("Optional: enable Accessibility later in System Settings if you add automation.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .frame(minWidth: 320)
    }

    private func requestMic() async -> Bool {
        await withCheckedContinuation { cont in
            AVCaptureDevice.requestAccess(for: .audio) { cont.resume(returning: $0) }
        }
    }
}
