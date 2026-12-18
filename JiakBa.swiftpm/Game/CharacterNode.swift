import Foundation
import SpriteKit

@MainActor
struct CharacterLook {
    let id: String
    let skin: SKColor
    let hair: SKColor
    let clothing: SKColor
    let trim: SKColor
    let shoes: SKColor
    let ink: SKColor
    let hasHairBun: Bool

    static let siti = CharacterLook(id: "siti", skin: color(0.72, 0.45, 0.32), hair: color(0.18, 0.14, 0.12), clothing: color(0.76, 0.35, 0.25), trim: color(0.97, 0.88, 0.63), shoes: color(0.23, 0.20, 0.20), ink: color(0.17, 0.16, 0.20), hasHairBun: false)
    static let ahma = CharacterLook(id: "ahma", skin: color(0.77, 0.62, 0.48), hair: color(0.55, 0.53, 0.49), clothing: color(0.77, 0.66, 0.49), trim: color(0.48, 0.58, 0.45), shoes: color(0.32, 0.28, 0.25), ink: color(0.17, 0.16, 0.20), hasHairBun: true)
    static let jun = CharacterLook(id: "jun", skin: color(0.83, 0.65, 0.51), hair: color(0.18, 0.14, 0.12), clothing: color(0.25, 0.52, 0.52), trim: color(0.97, 0.88, 0.63), shoes: color(0.23, 0.20, 0.20), ink: color(0.17, 0.16, 0.20), hasHairBun: false)
    static let uncleLim = CharacterLook(id: "uncleLim", skin: color(0.76, 0.60, 0.47), hair: color(0.55, 0.53, 0.49), clothing: color(0.48, 0.57, 0.51), trim: color(0.97, 0.88, 0.63), shoes: color(0.23, 0.20, 0.20), ink: color(0.17, 0.16, 0.20), hasHairBun: false)
    static let ahHuat = CharacterLook(id: "ahHuat", skin: color(0.77, 0.61, 0.47), hair: color(0.24, 0.20, 0.17), clothing: color(0.72, 0.32, 0.22), trim: color(0.97, 0.88, 0.63), shoes: color(0.23, 0.20, 0.20), ink: color(0.17, 0.16, 0.20), hasHairBun: false)
    static let rajan = CharacterLook(id: "rajan", skin: color(0.52, 0.34, 0.25), hair: color(0.15, 0.13, 0.12), clothing: color(0.28, 0.43, 0.37), trim: color(0.97, 0.88, 0.63), shoes: color(0.23, 0.20, 0.20), ink: color(0.17, 0.16, 0.20), hasHairBun: false)
    static let auntie = CharacterLook(id: "auntie", skin: color(0.76, 0.58, 0.45), hair: color(0.20, 0.16, 0.14), clothing: color(0.91, 0.68, 0.55), trim: color(0.97, 0.88, 0.63), shoes: color(0.23, 0.20, 0.20), ink: color(0.17, 0.16, 0.20), hasHairBun: true)

    private static func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> SKColor { SKColor(red: r, green: g, blue: b, alpha: 1) }
}

@MainActor
final class CharacterNode: SKSpriteNode {
    private(set) var facing: CGFloat = 1

    init(look: CharacterLook? = nil) {
        let look = look ?? .siti
        let texture = ArtFactory.characterTexture(look: look)
        super.init(texture: texture, color: .clear, size: CGSize(width: 64, height: 110))
        name = look.id
        zPosition = 20
        let idle = SKAction.repeatForever(.sequence([.scaleY(to: 1.015, duration: 1.1), .scaleY(to: 1, duration: 1.1)]))
        run(idle, withKey: "idle")
        let blink = SKAction.sequence([.wait(forDuration: 3.2), .setTexture(ArtFactory.characterTexture(look: look, eyesClosed: true)), .wait(forDuration: 0.12), .setTexture(texture)])
        run(.repeatForever(blink), withKey: "blink")
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func walk(to point: CGPoint, completion: (() -> Void)? = nil) {
        let deltaX = point.x - position.x
        facing = deltaX == 0 ? facing : (deltaX > 0 ? 1 : -1)
        xScale = abs(xScale) * facing
        removeAction(forKey: "walk")
        let distance = hypot(deltaX, point.y - position.y)
        let duration = max(0.15, TimeInterval(distance / Tuning.walkSpeed))
        let bob = SKAction.sequence([.moveBy(x: 0, y: 3, duration: 0.12), .moveBy(x: 0, y: -3, duration: 0.12)])
        let steps = SKAction.repeat(bob, count: max(1, Int(duration / 0.24)))
        let move = SKAction.move(to: point, duration: duration)
        move.timingMode = .easeInEaseOut
        let walk = SKAction.sequence([
            .group([move, steps]),
            .run { completion?() }
        ])
        run(walk, withKey: "walk")
    }

    func face(_ direction: CGFloat) { facing = direction >= 0 ? 1 : -1; xScale = abs(xScale) * facing }
    func setTalking(level: CGFloat) { yScale = 1 + min(0.04, max(0, level)) }
}
