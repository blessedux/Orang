import AppKit
import SpriteKit
import SwiftUI

struct OrangSpriteView: NSViewRepresentable {
    @Binding var animState: OrangAnimState

    func makeNSView(context: Context) -> SKView {
        let v = SKView(frame: .zero)
        v.allowsTransparency = true
        let scene = OrangScene(size: CGSize(width: 200, height: 200))
        v.presentScene(scene)
        context.coordinator.scene = scene
        scene.setState(animState)
        return v
    }

    func updateNSView(_ nsView: SKView, context: Context) {
        context.coordinator.scene?.setState(animState)
    }

    func makeCoordinator() -> Coord {
        Coord()
    }

    final class Coord {
        weak var scene: OrangScene?
    }
}
