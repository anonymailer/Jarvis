import Foundation
import AppKit
import Combine

@MainActor
final class JarvisCapabilityManager: ObservableObject {

    @Published private(set) var installedApplications: [String] = []
    @Published private(set) var runningApplications: [String] = []
    @Published private(set) var applicationURLs: [String: URL] = [:]

    @Published private(set) var discoveryStatus = "NOT SCANNED"
    @Published private(set) var lastDiscoveryDate: Date?

    private let fileManager = FileManager.default

    private var searchLocations: [URL] {
        [
            URL(fileURLWithPath: "/Applications"),
            URL(fileURLWithPath: "/System/Applications"),
            URL(fileURLWithPath: "/System/Library/CoreServices"),
            URL(fileURLWithPath: "/System/Library/CoreServices/Applications"),
            URL(fileURLWithPath: "/System/Volumes/Data/Applications"),
            URL(fileURLWithPath: "/System/Volumes/Data/System/Applications"),
            URL(fileURLWithPath: "/System/Cryptexes/App/System/Applications"),
            fileManager.homeDirectoryForCurrentUser
                .appendingPathComponent("Applications")
        ]
    }

    var availableCapabilities: Set<String> {

        var result: Set<String> = [
            "application_discovery",
            "running_application_discovery"
        ]

        if !applicationURLs.isEmpty {
            result.insert("application_launch")
        }

        return result
    }

    func discoverCapabilities() {

        var discoveredApps: [String: URL] = [:]

        for location in searchLocations {

            guard fileManager.fileExists(atPath: location.path),
                  let enumerator = fileManager.enumerator(
                    at: location,
                    includingPropertiesForKeys: nil,
                    options: [.skipsHiddenFiles]
                  ) else {
                continue
            }

            while let url = enumerator.nextObject() as? URL {

                guard url.pathExtension.caseInsensitiveCompare("app")
                        == .orderedSame else {
                    continue
                }

                let filename = url.deletingPathExtension().lastPathComponent

                discoveredApps[filename] = url

                if let bundle = Bundle(url: url) {

                    let displayName = bundle.object(
                        forInfoDictionaryKey: "CFBundleDisplayName"
                    ) as? String

                    let bundleName = bundle.object(
                        forInfoDictionaryKey: "CFBundleName"
                    ) as? String

                    if let displayName, !displayName.isEmpty {
                        discoveredApps[displayName] = url
                    }

                    if let bundleName, !bundleName.isEmpty {
                        discoveredApps[bundleName] = url
                    }
                }

                enumerator.skipDescendants()
            }
        }

        applicationURLs = discoveredApps

        installedApplications = Array(
            Set(discoveredApps.keys)
        ).sorted()

        refreshRunningApplications()

        lastDiscoveryDate = Date()
        discoveryStatus = "DISCOVERY COMPLETE"

        print("JARVIS APPLICATION DISCOVERY")
        print("Applications found: \(installedApplications.count)")
        print("Safari found: \(applicationURL(named: "Safari") != nil)")
    }

    func refreshRunningApplications() {

        runningApplications = NSWorkspace.shared
            .runningApplications
            .compactMap { $0.localizedName }
            .sorted()
    }

    func applicationURL(named name: String) -> URL? {

        let requestedName = normalized(name)

        guard !requestedName.isEmpty else {
            return nil
        }

        // First search discovered application names.

        if let match = applicationURLs.first(where: {
            normalized($0.key) == requestedName
        }) {
            return match.value
        }

        // Then search application locations directly.
        // This helps when macOS does not expose an app through
        // the initial directory enumeration.

        let possibleNames = [
            name,
            name.capitalized
        ]

        for location in searchLocations {

            for possibleName in possibleNames {

                let candidate = location
                    .appendingPathComponent(possibleName)
                    .appendingPathExtension("app")

                if fileManager.fileExists(atPath: candidate.path) {
                    return candidate
                }
            }
        }

        return nil
    }

    func isApplicationInstalled(named name: String) -> Bool {
        applicationURL(named: name) != nil
    }

    func isApplicationRunning(named name: String) -> Bool {

        let requestedName = normalized(name)

        return runningApplications.contains {
            normalized($0) == requestedName
        }
    }

    private func normalized(_ value: String) -> String {

        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .filter { $0.isLetter || $0.isNumber }
    }
}
