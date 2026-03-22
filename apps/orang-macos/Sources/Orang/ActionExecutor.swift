import AppKit
import Foundation

actor ActionExecutor {
    func execute(_ actions: [OrangAction]) async -> String {
        var lines: [String] = []
        for a in actions {
            switch a {
            case .noop:
                break
            case let .openPath(path, requiresConfirmation):
                if requiresConfirmation == true {
                    lines.append("Skipped \(path) (needs confirmation).")
                    continue
                }
                do {
                    try await openExpandedPath(path)
                    lines.append("Opened folder.")
                } catch {
                    OrangLogger.error("open_path: \(error.localizedDescription)")
                    lines.append("Could not open that path.")
                }
            case let .openApp(name, requiresConfirmation):
                if requiresConfirmation == true {
                    lines.append("Skipped app (needs confirmation).")
                    continue
                }
                let ok = await openApplication(named: name)
                lines.append(ok ? "Opened \(name)." : "Could not open \(name).")
            case let .setTimer(seconds, _, requiresConfirmation):
                if requiresConfirmation == true {
                    lines.append("Skipped timer (needs confirmation).")
                    continue
                }
                scheduleTimer(seconds: seconds)
                lines.append("Timer set for \(seconds) seconds.")
            case let .askConfirm(message):
                lines.append(message)
            }
        }
        return lines.joined(separator: " ")
    }

    private func openExpandedPath(_ path: String) async throws {
        let expanded = (path as NSString).expandingTildeInPath
        let url = URL(fileURLWithPath: expanded)
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw NSError(domain: "Orang", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing path"])
        }
        await MainActor.run {
            NSWorkspace.shared.open(url)
        }
    }

    private func openApplication(named name: String) async -> Bool {
        await MainActor.run {
            let workspace = NSWorkspace.shared
            if let bid = bundleId(for: name), !bid.isEmpty,
               let appURL = workspace.urlForApplication(withBundleIdentifier: bid)
            {
                workspace.open(appURL)
                return true
            }
            let apps = URL(fileURLWithPath: "/Applications", isDirectory: true)
            guard let contents = try? FileManager.default.contentsOfDirectory(
                at: apps,
                includingPropertiesForKeys: nil
            ) else { return false }
            let key = name.lowercased()
            if let match = contents.first(where: {
                $0.lastPathComponent.lowercased().contains(key) || key.contains($0.deletingPathExtension().lastPathComponent.lowercased())
            }) {
                workspace.open(match)
                return true
            }
            return false
        }
    }

    private func bundleId(for name: String) -> String? {
        let map: [String: String] = [
            "Safari": "com.apple.Safari",
            "Finder": "com.apple.finder",
            "Mail": "com.apple.mail",
            "Messages": "com.apple.MobileSMS",
            "Notes": "com.apple.Notes",
            "Terminal": "com.apple.Terminal",
            "Music": "com.apple.Music",
        ]
        return map[name]
    }

    private func scheduleTimer(seconds: Int) {
        Task {
            let ns = UInt64(seconds) * 1_000_000_000
            try? await Task.sleep(nanoseconds: ns)
            await MainActor.run {
                NSSound.beep()
                OrangLogger.info("Timer finished (\(seconds)s)")
            }
        }
    }
}
