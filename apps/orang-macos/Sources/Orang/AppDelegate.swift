import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: NSPanel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        OrangSession.shared.onAppear()

        let root = RootChromeView()
            .environmentObject(OrangSession.shared)

        let host = NSHostingController(rootView: root)
        let rect = NSRect(x: 80, y: 80, width: 260, height: 340)
        let p = NSPanel(
            contentRect: rect,
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        p.isFloatingPanel = true
        p.level = .floating
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.backgroundColor = .clear
        p.isOpaque = false
        p.hasShadow = true
        p.titleVisibility = .hidden
        p.titlebarAppearsTransparent = true
        p.contentViewController = host
        p.setFrame(rect, display: true)
        p.isMovableByWindowBackground = true
        p.center()
        p.orderFrontRegardless()
        panel = p
    }
}

private struct RootChromeView: View {
    @EnvironmentObject var session: OrangSession

    var body: some View {
        ZStack {
            if session.showOnboarding {
                OnboardingView(session: session)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            } else {
                FloatingOrangView(session: session)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(nsColor: .windowBackgroundColor).opacity(0.55))
                    )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
