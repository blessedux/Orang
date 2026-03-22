import AVFoundation
import Foundation
import Speech

@MainActor
final class VoiceService: NSObject, ObservableObject {
    @Published private(set) var isListening = false
    @Published private(set) var lastHeard: String = ""

    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en_US"))

    func requestAuthorization() async -> Bool {
        await withCheckedContinuation { cont in
            SFSpeechRecognizer.requestAuthorization { s in
                cont.resume(returning: s == .authorized)
            }
        }
    }

    func startListening(onPartial: @escaping (String) -> Void, onFinal: @escaping (String) -> Void) {
        stopListening()
        guard let rec = recognizer, rec.isAvailable else {
            onFinal("")
            return
        }

        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? session.setActive(true, options: .notifyOthersOnDeactivation)

        request = SFSpeechAudioBufferRecognitionRequest()
        guard let request else { return }
        request.shouldReportPartialResults = true

        let input = audioEngine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buf, _ in
            self?.request?.append(buf)
        }

        audioEngine.prepare()
        try? audioEngine.start()

        isListening = true
        task = rec.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let r = result {
                let t = r.bestTranscription.formattedString
                Task { @MainActor in
                    self.lastHeard = t
                }
                onPartial(t)
                if r.isFinal {
                    onFinal(t)
                    Task { @MainActor in self.stopListening() }
                }
            } else if error != nil {
                onFinal(self.lastHeard)
                Task { @MainActor in self.stopListening() }
            }
        }
    }

    func stopListening() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        request = nil
        task?.cancel()
        task = nil
        isListening = false
        try? AVAudioSession.sharedInstance().setActive(false)
    }
}
