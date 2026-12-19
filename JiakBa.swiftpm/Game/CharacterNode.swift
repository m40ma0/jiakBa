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
final class CharacterNode: SKNode {
    private(set) var facing: CGFloat = 1
    private let look: CharacterLook
    private let puppet = SKNode()
    private let torso = SKNode()
    private let leftArm = SKNode()
    private let rightArm = SKNode()
    private let leftLeg = SKNode()
    private let rightLeg = SKNode()
    private let shadow: SKShapeNode
    private let eyesOpen: [SKShapeNode]
    private let eyesClosed: [SKShapeNode]
    private let mouth: SKShapeNode
    private let walkingStick: SKShapeNode?

    init(look: CharacterLook? = nil) {
        let appearance = look ?? .siti
        self.look = appearance
        shadow = SKShapeNode(ellipseOf: CGSize(width: 56, height: 12))
        eyesOpen = [-7.0, 7.0].map { x in
            let eye = SKShapeNode(ellipseOf: CGSize(width: 3, height: 5))
            eye.position = CGPoint(x: x, y: 51)
            eye.fillColor = appearance.ink
            eye.strokeColor = .clear
            eye.zPosition = 2
            eye.isHidden = true
            return eye
        }
        eyesClosed = [-7.0, 7.0].map { x in
            let path = CGMutablePath()
            path.move(to: CGPoint(x: -2, y: 0))
            path.addLine(to: CGPoint(x: 2, y: 0))
            let eye = SKShapeNode(path: path)
            eye.position = CGPoint(x: x, y: 51)
            eye.strokeColor = appearance.ink
            eye.lineWidth = 1.5
            eye.zPosition = 2
            eye.isHidden = true
            return eye
        }
        mouth = SKShapeNode(ellipseOf: CGSize(width: 8, height: 2))
        mouth.position = CGPoint(x: 0, y: -5)
        mouth.fillColor = appearance.ink
        mouth.strokeColor = .clear
        mouth.zPosition = 2
        walkingStick = appearance.id == "ahma" ? SKShapeNode(rectOf: CGSize(width: 4, height: 58), cornerRadius: 2) : nil

        super.init()
        name = appearance.id
        zPosition = 20
        puppet.setScale(0.95)
        shadow.fillColor = appearance.ink.withAlphaComponent(0.16)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -48)
        shadow.zPosition = -2
        addChild(shadow)
        addChild(puppet)
        buildBody(for: appearance)
        if let walkingStick { puppet.addChild(walkingStick); configureWalkingStick(walkingStick, look: appearance) }
        setEyesClosed(false)
        startIdleMotion()
        startBlinking()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildBody(for look: CharacterLook) {
        let leftShoe = shape(size: CGSize(width: 21, height: 9), color: look.shoes, outline: look.ink, radius: 4)
        leftShoe.position = CGPoint(x: -11, y: -41)
        puppet.addChild(leftShoe)
        let rightShoe = shape(size: CGSize(width: 21, height: 9), color: look.shoes, outline: look.ink, radius: 4)
        rightShoe.position = CGPoint(x: 11, y: -41)
        puppet.addChild(rightShoe)

        leftLeg.position = CGPoint(x: -9, y: -17)
        rightLeg.position = CGPoint(x: 9, y: -17)
        let legColor = look.id == "ahma" ? look.clothing : look.shoes
        addLimb(to: leftLeg, size: CGSize(width: 12, height: 34), color: legColor, ink: look.ink, centerY: -13)
        addLimb(to: rightLeg, size: CGSize(width: 12, height: 34), color: legColor, ink: look.ink, centerY: -13)
        puppet.addChild(leftLeg)
        puppet.addChild(rightLeg)

        torso.position = CGPoint(x: 0, y: 8)
        let body = shape(size: CGSize(width: 42, height: 48), color: look.clothing, outline: look.ink, radius: 13)
        body.position = .zero
        torso.addChild(body)
        let trim = SKShapeNode(rectOf: CGSize(width: 7, height: 27), cornerRadius: 3)
        trim.fillColor = look.trim
        trim.strokeColor = look.ink
        trim.lineWidth = 1.5
        trim.position = CGPoint(x: 9, y: -1)
        torso.addChild(trim)
        if look.id == "siti" {
            let apron = shape(size: CGSize(width: 26, height: 27), color: look.trim, outline: look.ink, radius: 5)
            apron.position = CGPoint(x: 0, y: -13)
            torso.addChild(apron)
        }
        puppet.addChild(torso)

        leftArm.position = CGPoint(x: -19, y: 24)
        rightArm.position = CGPoint(x: 19, y: 24)
        addLimb(to: leftArm, size: CGSize(width: 11, height: 32), color: look.skin, ink: look.ink, centerY: -13)
        addLimb(to: rightArm, size: CGSize(width: 11, height: 32), color: look.skin, ink: look.ink, centerY: -13)
        puppet.addChild(leftArm)
        puppet.addChild(rightArm)

        let head = SKShapeNode(ellipseOf: CGSize(width: 37, height: 42))
        head.fillColor = look.skin
        head.strokeColor = look.ink
        head.lineWidth = 2
        head.position = CGPoint(x: 0, y: 45)
        puppet.addChild(head)
        let hair = SKShapeNode(ellipseOf: CGSize(width: 41, height: look.id == "ahma" ? 25 : 20))
        hair.fillColor = look.hair
        hair.strokeColor = look.ink
        hair.lineWidth = 1.5
        hair.position = CGPoint(x: 0, y: 62)
        puppet.addChild(hair)
        if look.hasHairBun {
            let bun = SKShapeNode(circleOfRadius: 9)
            bun.fillColor = look.hair
            bun.strokeColor = look.ink
            bun.lineWidth = 1.5
            bun.position = CGPoint(x: 18, y: 58)
            puppet.addChild(bun)
        }
        if look.id == "siti" {
            let scarf = SKShapeNode(ellipseOf: CGSize(width: 47, height: 51))
            scarf.fillColor = look.clothing
            scarf.strokeColor = look.ink
            scarf.lineWidth = 2
            scarf.position = CGPoint(x: 0, y: 43)
            scarf.zPosition = -1
            puppet.addChild(scarf)
            head.zPosition = 1
            hair.isHidden = true
        }
        for eye in eyesOpen + eyesClosed { puppet.addChild(eye) }
        mouth.position = CGPoint(x: 0, y: 34)
        puppet.addChild(mouth)
        puppet.zRotation = look.id == "ahma" ? -0.05 : 0
    }

    private func configureWalkingStick(_ stick: SKShapeNode, look: CharacterLook) {
        stick.fillColor = PaletteUIColor.wood
        stick.strokeColor = look.ink
        stick.lineWidth = 1.5
        stick.position = CGPoint(x: 25, y: -15)
        stick.zPosition = -1
        stick.name = "walking_stick"
    }

    private func shape(size: CGSize, color: SKColor, outline: SKColor, radius: CGFloat) -> SKShapeNode {
        let node = SKShapeNode(rectOf: size, cornerRadius: radius)
        node.fillColor = color
        node.strokeColor = outline
        node.lineWidth = 2
        return node
    }

    private func addLimb(to joint: SKNode, size: CGSize, color: SKColor, ink: SKColor, centerY: CGFloat) {
        let limb = shape(size: size, color: color, outline: ink, radius: size.width / 2)
        limb.position = CGPoint(x: 0, y: centerY)
        joint.addChild(limb)
    }

    private func startIdleMotion() {
        let breath = SKAction.repeatForever(.sequence([.scaleY(to: 1.015, duration: 1.1), .scaleY(to: 1, duration: 1.1)]))
        torso.run(breath, withKey: "breathing")
    }

    private func startBlinking() {
        let blink = SKAction.sequence([
            .wait(forDuration: 4, withRange: 2),
            .run { [weak self] in self?.setEyesClosed(true) },
            .wait(forDuration: 0.12),
            .run { [weak self] in self?.setEyesClosed(false) }
        ])
        run(.repeatForever(blink), withKey: "blink")
    }

    private func setEyesClosed(_ closed: Bool) {
        for eye in eyesOpen { eye.isHidden = closed }
        for eye in eyesClosed { eye.isHidden = !closed }
    }

    func walk(to point: CGPoint, completion: (() -> Void)? = nil) {
        let deltaX = point.x - position.x
        if deltaX != 0 { face(deltaX) }
        removeAction(forKey: "walk")
        beginWalkMotion()
        let distance = hypot(deltaX, point.y - position.y)
        let gaitSpeed = look.id == "ahma" ? Tuning.walkSpeed * 0.72 : Tuning.walkSpeed
        let duration = max(0.15, TimeInterval(distance / gaitSpeed))
        let move = SKAction.move(to: point, duration: duration)
        move.timingMode = .easeInEaseOut
        run(.sequence([move, .run { [weak self] in self?.endWalkMotion(); completion?() }]), withKey: "walk")
    }

    private func beginWalkMotion() {
        let period: TimeInterval = look.id == "ahma" ? 0.42 : 0.30
        let sweep: CGFloat = look.id == "ahma" ? 0.18 : 0.31
        leftLeg.run(.repeatForever(.sequence([.rotate(toAngle: sweep, duration: period / 2), .rotate(toAngle: -sweep, duration: period)])), withKey: "gait")
        rightLeg.run(.repeatForever(.sequence([.rotate(toAngle: -sweep, duration: period / 2), .rotate(toAngle: sweep, duration: period)])), withKey: "gait")
        leftArm.run(.repeatForever(.sequence([.rotate(toAngle: -0.24, duration: period / 2), .rotate(toAngle: 0.24, duration: period)])), withKey: "gait")
        rightArm.run(.repeatForever(.sequence([.rotate(toAngle: 0.24, duration: period / 2), .rotate(toAngle: -0.24, duration: period)])), withKey: "gait")
        let bounce = SKAction.sequence([.moveBy(x: 0, y: 3, duration: period / 2), .moveBy(x: 0, y: -3, duration: period / 2)])
        puppet.run(.repeatForever(bounce), withKey: "headBob")
        let squash = SKAction.sequence([.scaleY(to: 0.96, duration: 0.07), .scaleY(to: 1, duration: 0.11)])
        torso.run(.repeatForever(squash), withKey: "footContact")
        shadow.run(.repeatForever(.sequence([.scaleX(to: 0.9, duration: period / 2), .scaleX(to: 1, duration: period / 2)])), withKey: "stepShadow")
        walkingStick?.run(.repeatForever(.sequence([.rotate(toAngle: 0.14, duration: period / 2), .rotate(toAngle: -0.14, duration: period)])), withKey: "step")
    }

    private func endWalkMotion() {
        for part in [leftLeg, rightLeg, leftArm, rightArm, puppet, shadow, walkingStick].compactMap({ $0 }) {
            part.removeAction(forKey: "gait")
            part.removeAction(forKey: "headBob")
            part.removeAction(forKey: "stepShadow")
            part.removeAction(forKey: "step")
        }
        torso.removeAction(forKey: "footContact")
        leftLeg.zRotation = 0
        rightLeg.zRotation = 0
        leftArm.zRotation = 0
        rightArm.zRotation = 0
        puppet.position = .zero
        torso.yScale = 1
        shadow.xScale = 1
        walkingStick?.zRotation = 0
        startIdleMotion()
    }

    func face(_ direction: CGFloat) {
        let next: CGFloat = direction >= 0 ? 1 : -1
        guard next != facing else { return }
        removeAction(forKey: "turn")
        run(.sequence([
            .scaleX(to: 0.01, duration: 0.06),
            .run { [weak self] in self?.facing = next; self?.xScale = next * 0.01 },
            .scaleX(to: next, duration: 0.06)
        ]), withKey: "turn")
    }

    func sit() {
        zRotation = -0.025
        torso.position.y -= 7
        leftLeg.zRotation = -0.8
        rightLeg.zRotation = 0.8
        leftArm.zRotation = -0.35
        rightArm.zRotation = 0.35
    }

    func setTalking(level: CGFloat) {
        let open = min(1, max(0, level))
        mouth.yScale = 1 + open * 3
        torso.yScale = 1 + open * 0.025
    }
}
