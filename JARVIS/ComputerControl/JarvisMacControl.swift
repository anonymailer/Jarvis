import Foundation
import AppKit

@MainActor
final class JarvisMacControl {

    private let capabilityManager: JarvisCapabilityManager

    init(capabilityManager: JarvisCapabilityManager) {
        self.capabilityManager = capabilityManager
    }

    func openApplication(
        named name: String
    ) async -> JarvisToolExecutionResult {

        let applicationName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !applicationName.isEmpty else {
            return .failure("The application name is missing.")
        }

        guard let applicationURL =
                capabilityManager.applicationURL(named: applicationName) else {

            capabilityManager.discoverCapabilities()

            guard let refreshedURL =
                    capabilityManager.applicationURL(named: applicationName) else {

                return .failure(
                    "I couldn't find \(applicationName) among the discovered applications."
                )
            }

            return await launch(
                refreshedURL,
                name: applicationName
            )
        }

        return await launch(
            applicationURL,
            name: applicationName
        )
    }

    private func launch(
        _ applicationURL: URL,
        name: String
    ) async -> JarvisToolExecutionResult {

        let errorMessage: String? = await withCheckedContinuation {
            (continuation: CheckedContinuation<String?, Never>) in

            NSWorkspace.shared.openApplication(
                at: applicationURL,
                configuration: NSWorkspace.OpenConfiguration()
            ) { application, error in

                if let error {
                    continuation.resume(
                        returning: error.localizedDescription
                    )
                } else if application == nil {
                    continuation.resume(
                        returning: "macOS did not confirm the launch."
                    )
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }

        if let errorMessage {
            return .failure(
                "I couldn't launch \(name): \(errorMessage)"
            )
        }

        // Give macOS time to register the running application.

        for _ in 0..<10 {

            capabilityManager.refreshRunningApplications()

            let isRunning = NSWorkspace.shared.runningApplications.contains {
                $0.bundleURL?.standardizedFileURL ==
                applicationURL.standardizedFileURL
            }

            if isRunning {
                return .success(
                    "Certainly, Sir. \(name) is now running."
                )
            }

            try? await Task.sleep(
                nanoseconds: 300_000_000
            )
        }

        capabilityManager.refreshRunningApplications()

        if capabilityManager.isApplicationRunning(named: name) {

            return .success(
                "Certainly, Sir. \(name) is now running."
            )
        }

        return .failure(
            "\(name) was launched, but I couldn't verify that it is running."
        )
    }
}
