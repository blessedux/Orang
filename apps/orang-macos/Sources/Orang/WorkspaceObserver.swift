import AppKit
import Foundation

@MainActor
final class WorkspaceObserver: ObservableObject {
    @Published private(set) var frontmostAppName: String?

    private var obs: NSObjectProtocol?

    func start() {
        stop()
        obs = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] n in
            guard let self else { return }
            let app = n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            self.frontmostAppName = app?.localizedName
        }
        frontmostAppName = NSWorkspace.shared.frontmostApplication?.localizedName
    }

    func stop() {
        if let obs {
            NSWorkspace.shared.notificationCenter.removeObserver(obs)
        }
        obs = nil
    }
}
