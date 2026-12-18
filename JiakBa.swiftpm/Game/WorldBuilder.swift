import Foundation
import SpriteKit

@MainActor
enum WorldBuilder {
    static func build(in scene: WorldScene) {
        let sky = SKSpriteNode(color: LightingSystem.skyColor(hour: WorldClock.currentHour), size: CGSize(width: Tuning.worldWidth, height: 2500))
        sky.position = CGPoint(x: Tuning.worldWidth / 2, y: 1200)
        sky.zPosition = -100
        sky.name = "sky"
        scene.addChild(sky)

        for index in 0..<9 {
            let height = CGFloat(700 + (index % 4) * 170)
            let block = SKSpriteNode(color: index.isMultiple(of: 2) ? PaletteUIColor.mint : PaletteUIColor.paper, size: CGSize(width: 280, height: height))
            block.position = CGPoint(x: CGFloat(100 + index * 690), y: height / 2 + 110)
            block.zPosition = -60
            scene.addChild(block)
        }
        buildHDB(in: scene)
        buildFlatInterior(in: scene)
        buildStreet(in: scene)
        buildKopitiam(in: scene)
        addNeighbours(in: scene)
        let player = CharacterNode()
        player.position = CGPoint(x: WorldMap.segments[.busStop]!.x, y: WorldMap.segments[.busStop]!.y + 52)
        scene.player = player
        scene.addChild(player)
    }

    private static func buildHDB(in scene: WorldScene) {
        let wall = SKSpriteNode(color: PaletteUIColor.paper, size: CGSize(width: 1800, height: 2220))
        wall.position = CGPoint(x: 2600, y: 1170)
        // The facade stays behind every room prop (z >= 2) and character (z >= 15).
        wall.zPosition = -50
        wall.name = "HDB Block 88"
        scene.addChild(wall)
        for floor in 0..<12 {
            let floorY = CGFloat(150 + floor * 168)
            let rail = SKSpriteNode(color: floor.isMultiple(of: 2) ? PaletteUIColor.mint : PaletteUIColor.peach, size: CGSize(width: 1780, height: 5))
            rail.position = CGPoint(x: 2600, y: floorY)
            rail.zPosition = -20
            scene.addChild(rail)
            for window in 0..<8 {
                let lit = (floor + window).isMultiple(of: 4)
                let pane = SKSpriteNode(color: lit ? PaletteUIColor.butter : PaletteUIColor.teal, size: CGSize(width: 105, height: 75))
                pane.position = CGPoint(x: 1815 + CGFloat(window) * 220, y: floorY + 72)
                pane.zPosition = -10
                pane.name = "window_\(floor)_\(window)"
                scene.addChild(pane)
            }
            if [3, 6, 9].contains(floor) {
                let laundry = SKNode()
                laundry.position = CGPoint(x: 2240, y: floorY + 82)
                laundry.zPosition = -2
                laundry.name = "laundry_\(floor)"
                let pole = SKShapeNode(rectOf: CGSize(width: 188, height: 4))
                pole.fillColor = PaletteUIColor.ink
                pole.strokeColor = .clear
                laundry.addChild(pole)
                for shirt in 0..<3 {
                    let fabric = SKShapeNode(rectOf: CGSize(width: 34, height: 43), cornerRadius: 3)
                    fabric.fillColor = [PaletteUIColor.peach, PaletteUIColor.teal, PaletteUIColor.butter][shirt]
                    fabric.strokeColor = PaletteUIColor.ink
                    fabric.lineWidth = 2
                    fabric.position = CGPoint(x: -55 + CGFloat(shirt) * 55, y: 27)
                    laundry.addChild(fabric)
                }
                let sway = SKAction.repeatForever(.sequence([.rotate(toAngle: 0.025, duration: 1.6), .rotate(toAngle: -0.025, duration: 1.6)]))
                laundry.run(sway, withKey: "wind")
                scene.addChild(laundry)
            }
        }
        label("L7 · #07-88 · Ah Ma's flat", at: CGPoint(x: 2600, y: 590), size: 34, in: scene)
        for (index, room) in ["Kitchen", "Living room", "Bedroom", "Toilet"].enumerated() {
            label(room, at: CGPoint(x: 2140 + CGFloat(index) * 340, y: 515), size: 23, in: scene)
        }
    }

    private static func buildStreet(in scene: WorldScene) {
        let ground = SKSpriteNode(color: SKColor(red: 0.39, green: 0.43, blue: 0.42, alpha: 1), size: CGSize(width: Tuning.worldWidth, height: 150))
        ground.position = CGPoint(x: Tuning.worldWidth / 2, y: -5)
        ground.zPosition = 2
        scene.addChild(ground)
        let stops: [(ZoneID, SKColor, CGFloat, String)] = [
            (.busStop, PaletteUIColor.butter, 150, "BUS STOP"), (.walkway, PaletteUIColor.mint, 340, "COVERED WALKWAY"),
            (.voidDeck, PaletteUIColor.paper, 420, "VOID DECK"), (.liftL1, PaletteUIColor.teal, 150, "LIFT ▲")
        ]
        for (zone, color, width, title) in stops {
            guard let segment = WorldMap.segments[zone] else { continue }
            let prop = SKSpriteNode(color: color, size: CGSize(width: width, height: 110))
            prop.position = CGPoint(x: segment.x, y: 125)
            prop.zPosition = 3
            scene.addChild(prop)
            label(title, at: CGPoint(x: segment.x, y: 126), size: 18, in: scene)
        }
        prop("void_bench", color: PaletteUIColor.wood, size: CGSize(width: 150, height: 18), at: CGPoint(x: 1430, y: 152), z: 5, in: scene)
        prop("chess_table", color: PaletteUIColor.wood, size: CGSize(width: 90, height: 16), at: CGPoint(x: 1510, y: 190), z: 5, in: scene)
        for index in 0..<8 {
            let box = SKSpriteNode(color: index.isMultiple(of: 2) ? PaletteUIColor.teal : PaletteUIColor.rust, size: CGSize(width: 31, height: 27))
            box.position = CGPoint(x: 1340 + CGFloat(index) * 36, y: 185)
            box.zPosition = 5
            scene.addChild(box)
        }
        prop("bus_shelter_roof", color: PaletteUIColor.teal, size: CGSize(width: 210, height: 12), at: CGPoint(x: 260, y: 258), z: 4, in: scene)
        let tree = SKNode()
        tree.position = CGPoint(x: 540, y: 250)
        tree.zPosition = 4
        tree.name = "rainTree"
        let trunk = SKShapeNode(rectOf: CGSize(width: 28, height: 155), cornerRadius: 5)
        trunk.fillColor = PaletteUIColor.wood
        trunk.strokeColor = PaletteUIColor.ink
        trunk.lineWidth = 3
        trunk.position = CGPoint(x: 0, y: -65)
        tree.addChild(trunk)
        for (index, point) in [CGPoint(x: -44, y: 42), CGPoint(x: 0, y: 70), CGPoint(x: 43, y: 42), CGPoint(x: 0, y: 18)].enumerated() {
            let canopy = SKShapeNode(circleOfRadius: index == 1 ? 59 : 48)
            canopy.fillColor = index.isMultiple(of: 2) ? PaletteUIColor.tree : PaletteUIColor.green
            canopy.strokeColor = PaletteUIColor.ink
            canopy.lineWidth = 3
            canopy.position = point
            tree.addChild(canopy)
        }
        let sway = SKAction.repeatForever(.sequence([.rotate(toAngle: 0.025, duration: 1.8), .rotate(toAngle: -0.025, duration: 1.8)]))
        tree.run(sway, withKey: "wind")
        scene.addChild(tree)
        let bus = SKSpriteNode(color: PaletteUIColor.rust, size: CGSize(width: 180, height: 90))
        bus.position = CGPoint(x: 240, y: 170)
        bus.zPosition = 4
        scene.addChild(bus)
        label("Blk 88 · Toa Payoh", at: CGPoint(x: 2570, y: 2370), size: 25, in: scene)
    }

    private static func buildKopitiam(in scene: WorldScene) {
        let stall = SKSpriteNode(color: PaletteUIColor.green, size: CGSize(width: 750, height: 310))
        stall.position = CGPoint(x: 4820, y: 250)
        stall.zPosition = 3
        scene.addChild(stall)
        let signs = ["Ah Huat Kopi", "Chicken Rice", "Chwee Kueh", "Char Kway Teow"]
        for (index, sign) in signs.enumerated() {
            label(sign, at: CGPoint(x: 4535 + CGFloat(index) * 190, y: 345), size: 20, in: scene, color: .white)
        }
        for index in 0..<4 {
            let table = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 110, height: 12))
            table.position = CGPoint(x: 4580 + CGFloat(index) * 165, y: 190)
            table.zPosition = 4
            scene.addChild(table)
            let packet = SKSpriteNode(color: .white, size: CGSize(width: 18, height: 12))
            packet.position = CGPoint(x: table.position.x + 25, y: 204)
            packet.zPosition = 5
            packet.name = "chope_tissue_\(index)"
            scene.addChild(packet)
            let chair = SKSpriteNode(color: PaletteUIColor.rust, size: CGSize(width: 27, height: 33))
            chair.position = CGPoint(x: table.position.x - 39, y: 159)
            chair.zPosition = 4
            scene.addChild(chair)
        }
        prop("tray_return", color: PaletteUIColor.teal, size: CGSize(width: 115, height: 56), at: CGPoint(x: 5000, y: 168), z: 4, in: scene)
        label("TRAY RETURN", at: CGPoint(x: 5000, y: 170), size: 11, in: scene, color: .white)
    }

    private static func addNeighbours(in scene: WorldScene) {
        for floor in [2, 3, 4, 5, 6, 8, 10, 12] {
            let vignette = SKSpriteNode(color: floor.isMultiple(of: 2) ? PaletteUIColor.butter : PaletteUIColor.peach, size: CGSize(width: 36, height: 30))
            vignette.position = CGPoint(x: 2030 + CGFloat(floor % 4) * 360, y: CGFloat(155 + floor * 168))
            vignette.zPosition = 0
            vignette.name = "vignette_\(floor)"
            scene.addChild(vignette)
        }
        addNPC("npc_uncleLim", look: .uncleLim, position: CGPoint(x: 1450, y: 174), in: scene)
        addNPC("npc_aunties", look: .auntie, position: CGPoint(x: 2395, y: 615), in: scene)
        addNPC("npc_aunties_2", look: .auntie, position: CGPoint(x: 2450, y: 615), in: scene)
        addNPC("npc_ahHuat", look: .ahHuat, position: CGPoint(x: 4820, y: 174), in: scene)
        addNPC("npc_ahma_kitchen", look: .ahma, position: CGPoint(x: 3200, y: 612), in: scene)
        addNPC("npc_ahma_bedroom", look: .ahma, position: CGPoint(x: 3940, y: 612), in: scene)
        addNPC("npc_jun", look: .jun, position: CGPoint(x: 2545, y: 612), in: scene)
        addNPC("npc_rajan", look: .rajan, position: CGPoint(x: 4690, y: 174), in: scene)
    }

    private static func buildFlatInterior(in scene: WorldScene) {
        // Paper-cut furnishings along the flat's floor line, with bold outlines for the diorama style.
        prop("kitchen_counter", color: PaletteUIColor.green, size: CGSize(width: 210, height: 54), at: CGPoint(x: 2940, y: 658), z: 3, in: scene)
        prop("breakfast_shelf", color: PaletteUIColor.wood, size: CGSize(width: 300, height: 12), at: CGPoint(x: 2940, y: 742), z: 4, in: scene)
        prop("kitchen_table", color: PaletteUIColor.wood, size: CGSize(width: 145, height: 13), at: CGPoint(x: 3010, y: 586), z: 5, in: scene)
        prop("bowl", color: PaletteUIColor.butter, size: CGSize(width: 34, height: 19), at: CGPoint(x: 3010, y: 602), z: 6, in: scene)
        addClueGlow(name: "clue_bowl_glow", at: CGPoint(x: 3010, y: 602), size: CGSize(width: 76, height: 56), in: scene)
        prop("wok", color: PaletteUIColor.ink, size: CGSize(width: 48, height: 22), at: CGPoint(x: 2870, y: 697), z: 4, in: scene)
        prop("living_sofa", color: PaletteUIColor.teal, size: CGSize(width: 170, height: 52), at: CGPoint(x: 3295, y: 598), z: 4, in: scene)
        prop("television", color: PaletteUIColor.ink, size: CGSize(width: 78, height: 56), at: CGPoint(x: 3430, y: 665), z: 5, in: scene)
        prop("altar", color: PaletteUIColor.wood, size: CGSize(width: 52, height: 90), at: CGPoint(x: 3540, y: 650), z: 4, in: scene)
        prop("bed", color: PaletteUIColor.paper, size: CGSize(width: 175, height: 54), at: CGPoint(x: 3780, y: 588), z: 4, in: scene)
        prop("bed_pillow", color: PaletteUIColor.peach, size: CGSize(width: 36, height: 20), at: CGPoint(x: 3725, y: 607), z: 5, in: scene)
        prop("bedside_table", color: PaletteUIColor.wood, size: CGSize(width: 45, height: 38), at: CGPoint(x: 3890, y: 590), z: 4, in: scene)
        prop("standing_fan", color: PaletteUIColor.teal, size: CGSize(width: 11, height: 83), at: CGPoint(x: 3210, y: 620), z: 4, in: scene)
        let fan = SKShapeNode(circleOfRadius: 28)
        fan.fillColor = PaletteUIColor.mint
        fan.strokeColor = PaletteUIColor.ink
        fan.lineWidth = 4
        fan.position = CGPoint(x: 3210, y: 677)
        fan.zPosition = 5
        fan.name = "fan_blades"
        let spin = SKAction.repeatForever(.rotate(byAngle: .pi * 2, duration: 2.5))
        fan.run(spin, withKey: "breeze")
        scene.addChild(fan)
        for index in 0..<5 {
            let frame = SKSpriteNode(color: PaletteUIColor.butter, size: CGSize(width: 70, height: 54))
            frame.position = CGPoint(x: 3250 + CGFloat(index) * 86, y: 790)
            frame.zPosition = 2
            frame.name = "family_photo_\(index)"
            scene.addChild(frame)
        }
    }

    private static func addNPC(_ name: String, look: CharacterLook, position: CGPoint, in scene: WorldScene) {
        let npc = CharacterNode(look: look)
        npc.size = CGSize(width: 52, height: 88)
        npc.position = position
        npc.zPosition = 15
        npc.name = name
        if name == "npc_ahma_kitchen" { addBellyPatClue(to: npc) }
        scene.addChild(npc)
    }

    private static func addClueGlow(name: String, at point: CGPoint, size: CGSize, in scene: SKScene) {
        let glow = SKShapeNode(ellipseOf: size)
        glow.fillColor = .clear
        glow.strokeColor = PaletteUIColor.butter
        glow.lineWidth = 4
        glow.alpha = 0.8
        glow.position = point
        glow.zPosition = 8
        glow.name = name
        glow.run(.repeatForever(.sequence([
            .fadeAlpha(to: 0.35, duration: 0.7),
            .fadeAlpha(to: 0.9, duration: 0.7)
        ])), withKey: "clueGlow")
        scene.addChild(glow)
    }

    private static func addBellyPatClue(to ahMa: CharacterNode) {
        let glow = SKShapeNode(ellipseOf: CGSize(width: 70, height: 52))
        glow.fillColor = .clear
        glow.strokeColor = PaletteUIColor.butter
        glow.lineWidth = 4
        glow.alpha = 0.8
        glow.position = CGPoint(x: 0, y: -17)
        glow.zPosition = -1
        glow.name = "clue_belly_glow"
        glow.run(.repeatForever(.sequence([
            .fadeAlpha(to: 0.35, duration: 0.7),
            .fadeAlpha(to: 0.9, duration: 0.7)
        ])), withKey: "clueGlow")
        ahMa.addChild(glow)

        let hand = SKShapeNode(circleOfRadius: 8)
        hand.fillColor = SKColor(red: 0.77, green: 0.62, blue: 0.48, alpha: 1)
        hand.strokeColor = PaletteUIColor.ink
        hand.lineWidth = 2
        hand.position = CGPoint(x: 21, y: -6)
        hand.zPosition = 2
        hand.name = "clue_belly_pat_hand"
        hand.run(.repeatForever(.sequence([
            .move(to: CGPoint(x: 8, y: -17), duration: 0.35),
            .wait(forDuration: 0.25),
            .move(to: CGPoint(x: 21, y: -6), duration: 0.35),
            .wait(forDuration: 0.5)
        ])), withKey: "bellyPat")
        ahMa.addChild(hand)
    }

    private static func prop(_ name: String, color: SKColor, size: CGSize, at point: CGPoint, z: CGFloat, in scene: SKScene) {
        let item = SKShapeNode(rectOf: size, cornerRadius: min(size.width, size.height) * 0.16)
        item.fillColor = color
        item.strokeColor = PaletteUIColor.ink
        item.lineWidth = 3
        item.position = point
        item.zPosition = z
        item.name = name
        scene.addChild(item)
    }

    private static func label(_ text: String, at point: CGPoint, size: CGFloat, in scene: SKScene, color: SKColor = PaletteUIColor.ink) {
        let node = SKLabelNode(text: text)
        node.fontName = "AvenirNext-Bold"
        node.fontSize = size
        node.fontColor = color
        node.position = point
        node.zPosition = 4
        scene.addChild(node)
    }
}

private enum PaletteUIColor {
    static let ink = SKColor(red: 0.17, green: 0.16, blue: 0.20, alpha: 1)
    static let paper = SKColor(red: 0.95, green: 0.89, blue: 0.77, alpha: 1)
    static let mint = SKColor(red: 0.75, green: 0.89, blue: 0.82, alpha: 1)
    static let peach = SKColor(red: 0.96, green: 0.79, blue: 0.66, alpha: 1)
    static let butter = SKColor(red: 0.97, green: 0.89, blue: 0.63, alpha: 1)
    static let teal = SKColor(red: 0.18, green: 0.50, blue: 0.48, alpha: 1)
    static let rust = SKColor(red: 0.71, green: 0.32, blue: 0.23, alpha: 1)
    static let green = SKColor(red: 0.24, green: 0.56, blue: 0.37, alpha: 1)
    static let tree = SKColor(red: 0.19, green: 0.47, blue: 0.32, alpha: 1)
    static let wood = SKColor(red: 0.54, green: 0.35, blue: 0.23, alpha: 1)
}
