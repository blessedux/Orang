import AppKit
import SpriteKit

enum OrangAnimState: String {
    case idle
    case walking
    case listening
    case speaking
    case sleeping
}

final class OrangScene: SKScene {
    private let bodyNode = SKShapeNode()
    private var state: OrangAnimState = .idle
    private var walkPhase: CGFloat = 0

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        anchorPoint = CGPoint(x: 0.5, y: 0.35)

        let w: CGFloat = 56
        let h: CGFloat = 72
        let rect = CGRect(x: -w / 2, y: 0, width: w, height: h)
        bodyNode.path = CGPath(roundedRect: rect, cornerWidth: 18, cornerHeight: 18, transform: nil)
        bodyNode.fillColor = NSColor(calibratedRed: 0.85, green: 0.45, blue: 0.2, alpha: 0.95)
        bodyNode.strokeColor = NSColor(calibratedRed: 0.45, green: 0.22, blue: 0.08, alpha: 1)
        bodyNode.lineWidth = 2
        addChild(bodyNode)

        let face = SKShapeNode(circleOfRadius: 8)
        face.fillColor = NSColor(calibratedWhite: 0.25, alpha: 1)
        face.position = CGPoint(x: 0, y: h * 0.55)
        face.name = "face"
        bodyNode.addChild(face)

        setState(.idle)
    }

    func setState(_ s: OrangAnimState) {
        state = s
        removeAction(forKey: "walk")
        bodyNode.removeAction(forKey: "bob")
        switch s {
        case .idle:
            let bob = SKAction.sequence([
                SKAction.moveBy(x: 0, y: 3, duration: 0.9),
                SKAction.moveBy(x: 0, y: -3, duration: 0.9),
            ])
            bodyNode.run(SKAction.repeatForever(bob), withKey: "bob")
        case .walking:
            let wobble = SKAction.sequence([
                SKAction.rotate(toAngle: 0.06, duration: 0.25),
                SKAction.rotate(toAngle: -0.06, duration: 0.25),
            ])
            bodyNode.run(SKAction.repeatForever(wobble), withKey: "walk")
        case .listening:
            bodyNode.run(SKAction.repeatForever(SKAction.sequence([
                SKAction.scale(to: 1.05, duration: 0.35),
                SKAction.scale(to: 1.0, duration: 0.35),
            ])), withKey: "bob")
        case .speaking:
            bodyNode.run(SKAction.repeatForever(SKAction.sequence([
                SKAction.scale(to: 1.08, duration: 0.12),
                SKAction.scale(to: 1.0, duration: 0.12),
            ])), withKey: "bob")
        case .sleeping:
            let lean = SKAction.rotate(toAngle: -0.15, duration: 0.5)
            bodyNode.run(lean, withKey: "bob")
        }
    }

    override func update(_ currentTime: TimeInterval) {
        if state == .walking {
            walkPhase += 0.08
            bodyNode.position.x = sin(walkPhase) * 18
        }
    }
}
