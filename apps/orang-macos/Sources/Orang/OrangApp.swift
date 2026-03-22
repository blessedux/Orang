import SwiftUI

@main
struct OrangApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("Orang", systemImage: "hare.fill") {
            OrangMenuView(session: OrangSession.shared)
        }
    }
}
