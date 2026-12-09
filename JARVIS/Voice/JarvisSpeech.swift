import Foundation
import Speech
import AVFoundation
import Combine

@MainActor
final class JarvisSpeech: ObservableObject {

    @Published var isListening = false
    @Published var recognisedText = ""
    @Published var status = "VOICE READY"

    private let audioEngine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?

    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    private var silenceTimer: DispatchWorkItem?
    private var hasDetectedSpeech = false
    private var commandSubmitted = false

    var onCommand: ((String) -> Void)?

    init() {
        recognizer = SFSpeechRecognizer(
            locale: Locale(identifier: "en-GB")
        )
    }

    func startListening() async {

        guard !isListening else { return }

        status = "REQUESTING PERMISSIONS"
        recognisedText = ""

        let speechPermission = await requestSpeechPermission()

        guard speechPermission else {
            status = "SPEECH PERMISSION DENIED"
            return
        }

        let microphonePermission = await requestMicrophonePermission()

        guard microphonePermission else {
            status = "MICROPHONE PERMISSION DENIED"
            return
        }

        guard let recognizer, recognizer.isAvailable else {
            status = "SPEECH RECOGNITION UNAVAILABLE"
            return
        }

        do {
            try startRecognition(recognizer: recognizer)
        } catch {
            status = "VOICE ERROR: \(error.localizedDescription)"
            print("JARVIS speech error: \(error)")
        }
    }

    private func startRecognition(
        recognizer: SFSpeechRecognizer
    ) throws {

        recognitionTask?.cancel()
        recognitionTask = nil

        silenceTimer?.cancel()
        silenceTimer = nil

        hasDetectedSpeech = false
        commandSubmitted = false

        let recognitionRequest =
            SFSpeechAudioBufferRecognitionRequest()

        recognitionRequest.shouldReportPartialResults = true

        request = recognitionRequest

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        guard format.sampleRate > 0 else {
            throw NSError(
                domain: "JARVIS",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Microphone audio format is unavailable."
                ]
            )
        }

        inputNode.removeTap(onBus: 0)

        inputNode.installTap(
            onBus: 0,
            bufferSize: 1024,
            format: format
        ) { [weak self] buffer, _ in

            recognitionRequest.append(buffer)

            let rms = Self.calculateAudioLevel(buffer)

            Task { @MainActor in
                self?.handleAudioLevel(rms)
            }
        }

        recognitionTask = recognizer.recognitionTask(
            with: recognitionRequest
        ) { [weak self] result, error in

            Task { @MainActor in

                guard let self else { return }

                if let result {

                    let text = result.bestTranscription.formattedString

                    self.recognisedText = text

                    if result.isFinal {
                        self.finishRecognition(with: text)
                        return
                    }
                }

                if let error {
                    print("JARVIS recognition error: \(error)")
                    self.handleRecognitionError(error)
                }
            }
        }

        audioEngine.prepare()
        try audioEngine.start()

        isListening = true
        status = "LISTENING FOR COMMAND"
    }

    private static func calculateAudioLevel(
        _ buffer: AVAudioPCMBuffer
    ) -> Float {

        let frames = Int(buffer.frameLength)

        guard frames > 0 else { return 0 }

        if let channels = buffer.floatChannelData {

            let samples = channels[0]
            var sum: Float = 0

            for index in 0..<frames {
                sum += samples[index] * samples[index]
            }

            return sqrt(sum / Float(frames))
        }

        if let channels = buffer.int16ChannelData {

            let samples = channels[0]
            var sum: Float = 0

            for index in 0..<frames {
                let value = Float(samples[index]) / 32768
                sum += value * value
            }

            return sqrt(sum / Float(frames))
        }

        return 0
    }

    private func handleAudioLevel(_ level: Float) {

        guard isListening, !commandSubmitted else {
            return
        }

        // Detect the beginning of speech.
        if level > 0.012 {

            hasDetectedSpeech = true

            status = "HEARING YOU..."

            silenceTimer?.cancel()
            silenceTimer = nil

            return
        }

        // Once speech has started, wait for a pause.
        guard hasDetectedSpeech else {
            return
        }

        guard silenceTimer == nil else {
            return
        }

        let timer = DispatchWorkItem { [weak self] in

            Task { @MainActor in
                self?.finishAudioInput()
            }
        }

        silenceTimer = timer

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.4,
            execute: timer
        )
    }

    private func finishAudioInput() {

        guard isListening, !commandSubmitted else {
            return
        }

        commandSubmitted = true

        silenceTimer?.cancel()
        silenceTimer = nil

        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)

        request?.endAudio()

        isListening = false
        status = "PROCESSING COMMAND..."

        // Do not cancel recognitionTask here.
        // It needs to finish processing the audio.
    }

    private func finishRecognition(with text: String) {

        guard !commandSubmitted || !text.isEmpty else {
            return
        }

        commandSubmitted = true

        silenceTimer?.cancel()
        silenceTimer = nil

        if audioEngine.isRunning {
            audioEngine.stop()
        }

        audioEngine.inputNode.removeTap(onBus: 0)

        request?.endAudio()

        isListening = false

        let command = text.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        request = nil
        recognitionTask = nil

        if !command.isEmpty {
            recognisedText = command
            status = "COMMAND RECEIVED"
            onCommand?(command)
        } else {
            status = "NO COMMAND DETECTED"
        }
    }

    private func handleRecognitionError(_ error: Error) {

        guard !commandSubmitted else { return }

        silenceTimer?.cancel()
        silenceTimer = nil

        if audioEngine.isRunning {
            audioEngine.stop()
        }

        audioEngine.inputNode.removeTap(onBus: 0)

        request = nil
        recognitionTask = nil

        isListening = false

        status = "RECOGNITION ERROR: \(error.localizedDescription)"
    }

    func stopListening() {

        silenceTimer?.cancel()
        silenceTimer = nil

        if audioEngine.isRunning {
            audioEngine.stop()
        }

        audioEngine.inputNode.removeTap(onBus: 0)

        request?.endAudio()
        recognitionTask?.cancel()

        request = nil
        recognitionTask = nil

        isListening = false
        hasDetectedSpeech = false
        commandSubmitted = false

        status = "VOICE READY"
    }

    private func requestSpeechPermission() async -> Bool {

        await withCheckedContinuation { continuation in

            SFSpeechRecognizer.requestAuthorization { status in

                continuation.resume(
                    returning: status == .authorized
                )
            }
        }
    }

    private func requestMicrophonePermission() async -> Bool {

        await withCheckedContinuation { continuation in

            AVCaptureDevice.requestAccess(for: .audio) { granted in

                continuation.resume(returning: granted)
            }
        }
    }
}
