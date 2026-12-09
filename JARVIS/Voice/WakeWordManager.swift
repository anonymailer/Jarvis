import Foundation
import AVFoundation
import Combine

@MainActor
final class WakeWordManager: ObservableObject {

    @Published var isListening = false
    @Published var status = "WAKE WORD OFF"

    var onWakeWord: (() -> Void)?

    private let audioEngine = AVAudioEngine()

    private var pythonProcess: Process?
    private var inputPipe: Pipe?
    private var outputPipe: Pipe?

    private var audioConverter: AVAudioConverter?

    private var outputText = ""

    private let sampleRate = 16000.0

    private var pythonPath: String {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(
                "JARVIS-WakeWord/venv/bin/python"
            ).path
    }

    private var listenerPath: String {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(
                "JARVIS-WakeWord/listener.py"
            ).path
    }

    func start() async {

        guard !isListening else { return }

        status = "REQUESTING MICROPHONE..."

        let granted = await requestMicrophonePermission()

        guard granted else {
            status = "MICROPHONE PERMISSION DENIED"
            return
        }

        guard FileManager.default.fileExists(
            atPath: pythonPath
        ), FileManager.default.fileExists(
            atPath: listenerPath
        ) else {
            status = "WAKE WORD FILES NOT FOUND"
            return
        }

        do {

            try startPython()

            try startMicrophone()

            isListening = true
            status = "LISTENING FOR HEY JARVIS"

        } catch {

            stop()

            status = "WAKE WORD ERROR: \(error.localizedDescription)"

            print("JARVIS WAKE ERROR: \(error)")
        }
    }

    private func startPython() throws {

        let process = Process()

        let stdin = Pipe()
        let stdout = Pipe()

        process.executableURL = URL(
            fileURLWithPath: pythonPath
        )

        process.arguments = [listenerPath]

        process.standardInput = stdin
        process.standardOutput = stdout
        process.standardError = FileHandle.nullDevice

        process.environment = ProcessInfo.processInfo.environment

        stdout.fileHandleForReading.readabilityHandler = {
            [weak self] handle in

            let data = handle.availableData

            guard !data.isEmpty,
                  let text = String(
                    data: data,
                    encoding: .utf8
                  ) else {
                return
            }

            Task { @MainActor in
                self?.processOutput(text)
            }
        }

        try process.run()

        pythonProcess = process
        inputPipe = stdin
        outputPipe = stdout
    }

    private func processOutput(_ text: String) {

        outputText += text

        while let range = outputText.range(of: "\n") {

            let line = String(
                outputText[..<range.lowerBound]
            ).trimmingCharacters(in: .whitespacesAndNewlines)
            print("JARVIS WAKE DEBUG: \(line)")

            outputText.removeSubrange(
                ...range.lowerBound
            )

            if line == "READY" {
                status = "LISTENING FOR HEY JARVIS"
            }

            if line == "WAKE" {
                handleWakeWord()
                return
            }
        }
    }

    private func startMicrophone() throws {

        let inputNode = audioEngine.inputNode

        let inputFormat = inputNode.outputFormat(forBus: 0)

        guard let outputFormat = AVAudioFormat(
            commonFormat: .pcmFormatInt16,
            sampleRate: sampleRate,
            channels: 1,
            interleaved: false
        ) else {
            throw NSError(
                domain: "JARVIS",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Could not create microphone audio format."
                ]
            )
        }

        guard let converter = AVAudioConverter(
            from: inputFormat,
            to: outputFormat
        ) else {
            throw NSError(
                domain: "JARVIS",
                code: 2,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Could not create audio converter."
                ]
            )
        }

        audioConverter = converter

        inputNode.removeTap(onBus: 0)

        inputNode.installTap(
            onBus: 0,
            bufferSize: 4096,
            format: inputFormat
        ) { [weak self] buffer, _ in

            guard let self,
                  let converter = self.audioConverter,
                  let writer = self.inputPipe?.fileHandleForWriting else {
                return
            }

            let ratio =
                outputFormat.sampleRate / inputFormat.sampleRate

            let capacity = AVAudioFrameCount(
                Double(buffer.frameLength) * ratio + 32
            )

            guard let convertedBuffer = AVAudioPCMBuffer(
                pcmFormat: outputFormat,
                frameCapacity: capacity
            ) else {
                return
            }

            var suppliedInput = false
            var conversionError: NSError?

            let result = converter.convert(
                to: convertedBuffer,
                error: &conversionError
            ) { _, inputStatus in

                if suppliedInput {
                    inputStatus.pointee = .noDataNow
                    return nil
                }

                suppliedInput = true
                inputStatus.pointee = .haveData

                return buffer
            }

            guard result != .error,
                  let samples = convertedBuffer.int16ChannelData?[0],
                  convertedBuffer.frameLength > 0 else {
                return
            }

            let count = Int(convertedBuffer.frameLength) * 2

            let audioData = Data(
                bytes: samples,
                count: count
            )

            try? writer.write(contentsOf: audioData)
        }

        audioEngine.prepare()

        try audioEngine.start()
    }

    private func handleWakeWord() {

        guard isListening else { return }

        print("JARVIS: HEY JARVIS DETECTED")

        stop()

        status = "JARVIS ACTIVATED"

        onWakeWord?()
    }

    func stop() {

        isListening = false

        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)

        audioConverter = nil

        if let writer = inputPipe?.fileHandleForWriting {
            try? writer.close()
        }

        if let process = pythonProcess,
           process.isRunning {
            process.terminate()
        }

        pythonProcess = nil
        inputPipe = nil
        outputPipe = nil

        status = "WAKE WORD OFF"
    }

    private func requestMicrophonePermission() async -> Bool {

        await withCheckedContinuation { continuation in

            AVCaptureDevice.requestAccess(for: .audio) { granted in

                continuation.resume(returning: granted)
            }
        }
    }
}
