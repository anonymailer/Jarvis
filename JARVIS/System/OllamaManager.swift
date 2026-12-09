import Foundation
import Combine
@MainActor
final class OllamaManager: ObservableObject {
    @Published var isRunning = false
    @Published var status = "AI ENGINE OFFLINE"
    private var process: Process?
    private let ollamaPath =
        "/opt/homebrew/Cellar/ollama/0.30.8/bin/ollama"
    private let apiURL =
        URL(string: "http://127.0.0.1:11434")!
    func start() async {
        status = "STARTING AI ENGINE..."
        // Reuse an existing Ollama server if one is already running.
        if await checkConnection() {
            isRunning = true
            status = "AI ENGINE ONLINE"
            return
        }
        let newProcess = Process()
        newProcess.executableURL =
            URL(fileURLWithPath: ollamaPath)
        newProcess.arguments = ["serve"]
        newProcess.environment =
            ProcessInfo.processInfo.environment.merging(
                ["PATH": "/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"]
            ) { _, new in new }
        newProcess.standardOutput = FileHandle.nullDevice
        newProcess.standardError = FileHandle.nullDevice
        do {
            try newProcess.run()
            process = newProcess
            for _ in 0..<60 {
                if await checkConnection() {
                    isRunning = true
                    status = "AI ENGINE ONLINE"
                    return
                }
                if !newProcess.isRunning {
                    process = nil
                    status = "OLLAMA FAILED TO START"
                    return
                }
                try? await Task.sleep(
                    for: .milliseconds(500)
                )
            }
            status = "OLLAMA STARTED BUT NOT RESPONDING"
        } catch {
            status = "STARTUP FAILED: \(error.localizedDescription)"
        }
    }
    func stop() {
        if let process,
           process.isRunning {
            process.terminate()
        }
        process = nil
        isRunning = false
        status = "AI ENGINE OFFLINE"
    }
    private func checkConnection() async -> Bool {
        do {
            var request = URLRequest(url: apiURL)
            request.httpMethod = "GET"
            request.timeoutInterval = 2
            let (_, response) =
                try await URLSession.shared.data(for: request)
            return (response as? HTTPURLResponse)?.statusCode == 200
        } catch {
            return false
        }
    }
}
