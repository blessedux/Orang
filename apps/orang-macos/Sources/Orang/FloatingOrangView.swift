import SwiftUI

struct FloatingOrangView: View {
    @ObservedObject var session: OrangSession

    var body: some View {
        VStack(spacing: 6) {
            OrangSpriteView(animState: $session.animState)
                .frame(width: 200, height: 200)
            if !session.caption.isEmpty {
                Text(session.caption)
                    .font(.caption)
                    .padding(6)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
            }
            HStack(spacing: 8) {
                Button {
                    session.voice.startListening(
                        onPartial: { _ in
                            Task { @MainActor in session.animState = .listening }
                        },
                        onFinal: { text in
                            Task {
                                await session.handleVoiceCommand(text)
                            }
                        }
                    )
                } label: {
                    Label(session.voice.isListening ? "Listening…" : "Hold to speak", systemImage: "mic.fill")
                }
                .disabled(session.voice.isListening)

                if session.voice.isListening {
                    Button("Stop") {
                        session.voice.stopListening()
                    }
                }
            }
            .padding(.bottom, 8)
        }
        .padding(12)
    }
}
