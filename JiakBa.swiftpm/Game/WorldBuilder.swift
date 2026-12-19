import Foundation
import SpriteKit

@MainActor
enum WorldBuilder {
    static func build(in scene: WorldScene) {
        let hour = scene.gameState?.worldHour ?? WorldClock.currentHour
        let sky = SKSpriteNode(texture: ArtFactory.gradientTexture(name: "world-sky", top: LightingSystem.skyColor(hour: hour), bottom: PaletteUIColor.sky, size: CGSize(width: Tuning.worldWidth, height: 2500)))
        sky.size = CGSize(width: Tuning.worldWidth, height: 2500)
        sky.position = CGPoint(x: Tuning.worldWidth / 2, y: 1200)
        sky.zPosition = -100
        sky.name = "sky"
        scene.addChild(sky)
        WorldArt.buildParallaxLayers(in: scene)
        buildHDB(in: scene, hour: hour)
        buildLift(in: scene)
        buildLiftVignettes(in: scene)
        buildFlatInterior(in: scene, hour: hour)
        buildStreet(in: scene)
        buildKopitiam(in: scene)
        addNeighbours(in: scene)
        WorldArt.addFacadeDetails(in: scene)
        WorldArt.addInteriorDetails(in: scene)
        WorldArt.addWeatherDecor(in: scene)
        let player = CharacterNode()
        player.position = CGPoint(x: WorldMap.segments[.busStop]!.x, y: WorldMap.segments[.busStop]!.y + 52)
        scene.player = player
        scene.addChild(player)
    }

    private static func buildHDB(in scene: WorldScene, hour: Double) {
        let wallSize = CGSize(width: 1800, height: 2220)
        let wall = SKSpriteNode(texture: ArtFactory.gradientTexture(name: "hdb-wall", top: PaletteUIColor.hdbCream, bottom: PaletteUIColor.hdbShade, size: wallSize), size: wallSize)
        wall.position = CGPoint(x: 2600, y: 1170)
        // The facade stays behind every room prop (z >= 2) and character (z >= 15).
        wall.zPosition = -50
        wall.name = "HDB Block 88"
        scene.addChild(wall)
        let foundationShadow = SKShapeNode(rectOf: CGSize(width: 1810, height: 24))
        foundationShadow.fillColor = PaletteUIColor.ink.withAlphaComponent(0.18)
        foundationShadow.strokeColor = .clear
        foundationShadow.position = CGPoint(x: 2600, y: 65)
        foundationShadow.zPosition = 4
        scene.addChild(foundationShadow)
        let outline = SKShapeNode(rectOf: wallSize)
        outline.fillColor = .clear
        outline.strokeColor = PaletteUIColor.ink
        outline.lineWidth = 2
        outline.position = wall.position
        outline.zPosition = -47
        scene.addChild(outline)
        let grain = SKSpriteNode(texture: ArtFactory.paperGrainTexture(size: wallSize), size: wallSize)
        grain.position = wall.position
        grain.zPosition = -48
        grain.name = "hdb_paper_grain"
        scene.addChild(grain)
        let windowsByFloor = [[0, 1, 4, 6], [0, 3, 5, 7], [1, 2, 6], [2, 4, 5, 7]]
        for floor in 0..<12 {
            let floorY = CGFloat(150 + floor * 168)
            let slabShadow = SKShapeNode(rectOf: CGSize(width: 1780, height: 18))
            slabShadow.fillColor = PaletteUIColor.ink.withAlphaComponent(0.16)
            slabShadow.strokeColor = .clear
            slabShadow.position = CGPoint(x: 2600, y: floorY - 12)
            slabShadow.zPosition = -21
            scene.addChild(slabShadow)
            let rail = SKShapeNode(rectOf: CGSize(width: 1780, height: 8))
            rail.fillColor = floor.isMultiple(of: 2) ? PaletteUIColor.mint : PaletteUIColor.peach
            rail.strokeColor = PaletteUIColor.ink
            rail.lineWidth = 2
            rail.position = CGPoint(x: 2600, y: floorY)
            rail.zPosition = -20
            scene.addChild(rail)
            let layout = windowsByFloor[floor % windowsByFloor.count]
            for window in layout {
                let lit = LightingSystem.isNight(hour) && !(floor + window).isMultiple(of: 3)
                let pane = SKShapeNode(rectOf: CGSize(width: 105, height: 75))
                pane.fillColor = lit ? PaletteUIColor.butter : PaletteUIColor.teal
                pane.strokeColor = PaletteUIColor.ink
                pane.lineWidth = 2
                pane.position = CGPoint(x: 1815 + CGFloat(window) * 220, y: floorY + 72)
                pane.zPosition = -10
                pane.name = "window_\(floor)_\(window)"
                scene.addChild(pane)
                let glowSize = CGSize(width: 124, height: 92)
                let glow = SKSpriteNode(texture: ArtFactory.glowTexture(name: "hdb-window", color: PaletteUIColor.butter, size: glowSize), size: glowSize)
                glow.position = pane.position
                glow.zPosition = -12
                glow.blendMode = .add
                glow.alpha = lit ? 0.32 : 0
                glow.name = "windowGlow_\(floor)_\(window)"
                scene.addChild(glow)
                let mullion = SKShapeNode(rectOf: CGSize(width: 4, height: 71))
                mullion.fillColor = PaletteUIColor.ink
                mullion.strokeColor = .clear
                mullion.position = pane.position
                mullion.zPosition = -9
                scene.addChild(mullion)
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
        label("L7 · #07-88 · Ah Ma's flat", at: CGPoint(x: 2210, y: 930), size: 26, in: scene)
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
        addNPC("npc_uncleLim", look: .uncleLim, position: CGPoint(x: 1450, y: 174), in: scene)
        addNPC("npc_aunties", look: .auntie, position: CGPoint(x: 2395, y: 615), in: scene)
        addNPC("npc_aunties_2", look: .auntie, position: CGPoint(x: 2450, y: 615), in: scene)
        addNPC("npc_ahHuat", look: .ahHuat, position: CGPoint(x: 4820, y: 174), in: scene)
        addNPC("npc_ahma_kitchen", look: .ahma, position: CGPoint(x: 3100, y: 610), in: scene)
        addNPC("npc_ahma_bedroom", look: .ahma, position: CGPoint(x: 3940, y: 612), in: scene)
        addNPC("npc_jun", look: .jun, position: CGPoint(x: 2545, y: 612), in: scene)
        addNPC("npc_rajan", look: .rajan, position: CGPoint(x: 4690, y: 174), in: scene)
    }

    private static func buildFlatInterior(in scene: WorldScene, hour: Double) {
        let roomPanels: [(name: String, x: CGFloat, width: CGFloat, top: SKColor, base: SKColor)] = [
            ("kitchen", 2865, 780, PaletteUIColor.butter, PaletteUIColor.peach),
            ("living", 3455, 400, PaletteUIColor.mint, PaletteUIColor.paper),
            ("bedroom", 3892, 474, PaletteUIColor.sky, PaletteUIColor.paper)
        ]
        for room in roomPanels {
            let panelSize = CGSize(width: room.width, height: 430)
            let panel = SKSpriteNode(texture: ArtFactory.gradientTexture(name: "flat-\(room.name)", top: room.top, bottom: room.base, size: panelSize), size: panelSize)
            panel.position = CGPoint(x: room.x, y: 785)
            panel.zPosition = 0
            panel.name = "flat_\(room.name)_wall"
            scene.addChild(panel)
            let outline = SKShapeNode(rectOf: panelSize)
            outline.fillColor = .clear
            outline.strokeColor = PaletteUIColor.ink
            outline.lineWidth = 2
            outline.position = panel.position
            outline.zPosition = 0.2
            scene.addChild(outline)
            let grain = SKSpriteNode(texture: ArtFactory.paperGrainTexture(size: panelSize), size: panelSize)
            grain.position = panel.position
            grain.zPosition = 0.3
            scene.addChild(grain)
            let wallFootShadow = SKShapeNode(rectOf: CGSize(width: room.width, height: 18))
            wallFootShadow.fillColor = PaletteUIColor.ink.withAlphaComponent(0.15)
            wallFootShadow.strokeColor = .clear
            wallFootShadow.position = CGPoint(x: room.x, y: 560)
            wallFootShadow.zPosition = 0.4
            scene.addChild(wallFootShadow)
        }

        let moonlightSize = CGSize(width: 285, height: 210)
        let moonlight = SKSpriteNode(texture: ArtFactory.glowTexture(name: "flat-moonlight", color: PaletteUIColor.sky, size: moonlightSize), size: moonlightSize)
        moonlight.position = CGPoint(x: 2785, y: 830)
        moonlight.zPosition = 0.5
        moonlight.blendMode = .add
        moonlight.alpha = LightingSystem.isNight(hour) ? 0.7 : 0
        moonlight.name = "window_moonlight"
        scene.addChild(moonlight)
        let windowSky = SKSpriteNode(color: PaletteUIColor.sky, size: CGSize(width: 220, height: 142))
        windowSky.position = CGPoint(x: 2785, y: 830)
        windowSky.zPosition = 1
        windowSky.name = "flat_window_sky"
        scene.addChild(windowSky)
        for point in [CGPoint(x: 2675, y: 830), CGPoint(x: 2895, y: 830)] {
            let jamb = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 10, height: 158))
            jamb.position = point
            jamb.zPosition = 2
            scene.addChild(jamb)
        }
        let windowSill = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 230, height: 10))
        windowSill.position = CGPoint(x: 2785, y: 751)
        windowSill.zPosition = 2
        scene.addChild(windowSill)
        let windowHeader = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 230, height: 10))
        windowHeader.position = CGPoint(x: 2785, y: 909)
        windowHeader.zPosition = 2
        scene.addChild(windowHeader)
        let windowBar = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 5, height: 142))
        windowBar.position = CGPoint(x: 2785, y: 830)
        windowBar.zPosition = 2
        scene.addChild(windowBar)

        let terrazzo = SKShapeNode(rectOf: CGSize(width: 1650, height: 42))
        terrazzo.fillColor = PaletteUIColor.terrazzo
        terrazzo.strokeColor = PaletteUIColor.ink
        terrazzo.lineWidth = 2
        terrazzo.position = CGPoint(x: 3300, y: 530)
        terrazzo.zPosition = 1
        terrazzo.name = "flat_terrazzo_floor"
        scene.addChild(terrazzo)
        let floorShadow = SKShapeNode(ellipseOf: CGSize(width: 1690, height: 30))
        floorShadow.fillColor = PaletteUIColor.ink.withAlphaComponent(0.18)
        floorShadow.strokeColor = .clear
        floorShadow.position = CGPoint(x: 3300, y: 506)
        floorShadow.zPosition = 0.5
        scene.addChild(floorShadow)
        for index in 0..<22 {
            let fleck = SKShapeNode(circleOfRadius: CGFloat(2 + index % 3))
            fleck.fillColor = PaletteUIColor.terrazzoFleck.withAlphaComponent(0.78)
            fleck.strokeColor = .clear
            fleck.position = CGPoint(x: 2500 + CGFloat(index) * 74, y: 514 + CGFloat(index % 4) * 10)
            fleck.zPosition = 2
            scene.addChild(fleck)
        }
        let skirting = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 1650, height: 12))
        skirting.position = CGPoint(x: 3300, y: 560)
        skirting.zPosition = 2
        scene.addChild(skirting)
        for dividerX in [3260.0, 3650.0] {
            let divider = SKSpriteNode(color: PaletteUIColor.peach, size: CGSize(width: 14, height: 430))
            divider.position = CGPoint(x: dividerX, y: 785)
            divider.zPosition = 2
            divider.name = "flat_room_divider"
            scene.addChild(divider)
        }

        let lampGlowSize = CGSize(width: 164, height: 164)
        let lampGlow = SKSpriteNode(texture: ArtFactory.glowTexture(name: "ceiling-lamp", color: PaletteUIColor.sodium, size: lampGlowSize), size: lampGlowSize)
        lampGlow.position = CGPoint(x: 3380, y: 925)
        lampGlow.zPosition = 3
        lampGlow.blendMode = .add
        lampGlow.run(.repeatForever(.sequence([.fadeAlpha(to: 0.22, duration: 1.2), .fadeAlpha(to: 0.1, duration: 1.2)])), withKey: "lampGlow")
        scene.addChild(lampGlow)
        let ceilingLamp = SKShapeNode(ellipseOf: CGSize(width: 86, height: 16))
        ceilingLamp.fillColor = PaletteUIColor.butter
        ceilingLamp.strokeColor = PaletteUIColor.ink
        ceilingLamp.lineWidth = 2
        ceilingLamp.position = CGPoint(x: 3380, y: 950)
        ceilingLamp.zPosition = 4
        ceilingLamp.name = "flat_ceiling_lamp"
        scene.addChild(ceilingLamp)
        let nightPoolSize = CGSize(width: 650, height: 210)
        let nightPool = SKSpriteNode(texture: ArtFactory.glowTexture(name: "ceiling-pool", color: PaletteUIColor.sodium, size: nightPoolSize), size: nightPoolSize)
        nightPool.position = CGPoint(x: 3380, y: 584)
        nightPool.zPosition = 2.5
        nightPool.blendMode = .add
        nightPool.alpha = LightingSystem.isNight(hour) ? 0.9 : 0
        nightPool.name = "ceiling_lamp_pool"
        scene.addChild(nightPool)

        // Room furnishings sit above the facade's window layer, with characters in front.
        prop("kitchen_counter", color: PaletteUIColor.green, size: CGSize(width: 210, height: 54), at: CGPoint(x: 2940, y: 658), z: 3, in: scene)
        prop("breakfast_shelf", color: PaletteUIColor.wood, size: CGSize(width: 300, height: 12), at: CGPoint(x: 2940, y: 742), z: 4, in: scene)
        prop("dining_chair_back", color: PaletteUIColor.wood, size: CGSize(width: 52, height: 54), at: CGPoint(x: 3100, y: 600), z: 3, in: scene)
        prop("dining_chair_seat", color: PaletteUIColor.wood, size: CGSize(width: 60, height: 9), at: CGPoint(x: 3100, y: 574), z: 3, in: scene)
        prop("dining_table_apron", color: PaletteUIColor.wood, size: CGSize(width: 180, height: 36), at: CGPoint(x: 3070, y: 565), z: 5, in: scene)
        prop("kitchen_table", color: PaletteUIColor.wood, size: CGSize(width: 180, height: 13), at: CGPoint(x: 3070, y: 586), z: 7, in: scene)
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
        npc.position = position
        npc.zPosition = 15
        npc.name = name
        if name == "npc_ahma_kitchen" {
            npc.zPosition = 4
            npc.sit()
            addBellyPatClue(to: npc)
        }
        scene.addChild(npc)
    }

    private static func buildLift(in scene: WorldScene) {
        let shaft = SKShapeNode(rectOf: CGSize(width: 142, height: 650), cornerRadius: 8)
        shaft.fillColor = PaletteUIColor.ink
        shaft.strokeColor = PaletteUIColor.paper
        shaft.lineWidth = 5
        shaft.alpha = 0.94
        shaft.position = CGPoint(x: 1900, y: 365)
        shaft.zPosition = 1
        shaft.name = "lift_shaft"
        scene.addChild(shaft)

        let car = SKNode()
        car.position = CGPoint(x: 1900, y: 122)
        car.zPosition = 10
        car.name = "lift_car"
        let cabin = SKShapeNode(rectOf: CGSize(width: 124, height: 158), cornerRadius: 8)
        cabin.fillColor = PaletteUIColor.teal
        cabin.strokeColor = PaletteUIColor.ink
        cabin.lineWidth = 4
        car.addChild(cabin)
        let door = SKSpriteNode(color: PaletteUIColor.paper, size: CGSize(width: 72, height: 140))
        door.position = CGPoint(x: 19, y: -3)
        door.name = "lift_car_door"
        car.addChild(door)
        let seam = SKSpriteNode(color: PaletteUIColor.ink, size: CGSize(width: 3, height: 138))
        seam.position = CGPoint(x: 19, y: -3)
        car.addChild(seam)
        let floor = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 114, height: 8))
        floor.position = CGPoint(x: 0, y: -72)
        car.addChild(floor)
        scene.addChild(car)
    }

    private static func buildLiftVignettes(in scene: WorldScene) {
        let positions: [CGFloat] = [180, 270, 360, 450, 540]
        let labels = ["L2 · Homework", "L3 · Dinner", "L4 · Getai", "L5 · Dancing", "L6 · Cat"]
        for index in positions.indices {
            let vignette = SKNode()
            vignette.position = CGPoint(x: 2110, y: positions[index])
            vignette.zPosition = 1
            vignette.name = "lift_vignette_\(index + 2)"
            let card = SKShapeNode(rectOf: CGSize(width: 144, height: 82), cornerRadius: 8)
            card.fillColor = [PaletteUIColor.butter, PaletteUIColor.peach, PaletteUIColor.mint, PaletteUIColor.teal, PaletteUIColor.paper][index]
            card.strokeColor = PaletteUIColor.ink
            card.lineWidth = 3
            vignette.addChild(card)
            let floor = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 126, height: 5))
            floor.position = CGPoint(x: 0, y: -27)
            vignette.addChild(floor)
            let caption = SKLabelNode(text: labels[index])
            caption.fontName = "AvenirNext-Bold"
            caption.fontSize = 10
            caption.fontColor = PaletteUIColor.ink
            caption.position = CGPoint(x: 0, y: 30)
            vignette.addChild(caption)

            switch index {
            case 0:
                addMiniPerson(in: vignette, at: CGPoint(x: -32, y: -6), clothing: PaletteUIColor.teal)
                let desk = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 58, height: 7))
                desk.position = CGPoint(x: 28, y: -10)
                vignette.addChild(desk)
                let book = SKSpriteNode(color: PaletteUIColor.rust, size: CGSize(width: 18, height: 5))
                book.position = CGPoint(x: 28, y: -4)
                vignette.addChild(book)
            case 1:
                let table = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 62, height: 8))
                table.position = CGPoint(x: 0, y: -9)
                vignette.addChild(table)
                addMiniPerson(in: vignette, at: CGPoint(x: -39, y: -4), clothing: PaletteUIColor.rust)
                addMiniPerson(in: vignette, at: CGPoint(x: 0, y: 0), clothing: PaletteUIColor.teal)
                addMiniPerson(in: vignette, at: CGPoint(x: 39, y: -4), clothing: PaletteUIColor.green)
            case 2:
                let tv = SKShapeNode(rectOf: CGSize(width: 42, height: 28), cornerRadius: 3)
                tv.fillColor = PaletteUIColor.ink
                tv.strokeColor = PaletteUIColor.teal
                tv.lineWidth = 3
                tv.position = CGPoint(x: 37, y: -3)
                vignette.addChild(tv)
                addMiniPerson(in: vignette, at: CGPoint(x: -30, y: -3), clothing: PaletteUIColor.peach)
            case 3:
                addMiniPerson(in: vignette, at: CGPoint(x: -24, y: -4), clothing: PaletteUIColor.rust)
                addMiniPerson(in: vignette, at: CGPoint(x: 22, y: -4), clothing: PaletteUIColor.teal)
                vignette.run(.repeatForever(.sequence([.rotate(toAngle: 0.035, duration: 0.5), .rotate(toAngle: -0.035, duration: 0.5)])), withKey: "dance")
            default:
                let ledge = SKSpriteNode(color: PaletteUIColor.wood, size: CGSize(width: 76, height: 8))
                ledge.position = CGPoint(x: 0, y: -14)
                vignette.addChild(ledge)
                let cat = SKShapeNode(ellipseOf: CGSize(width: 42, height: 22))
                cat.fillColor = PaletteUIColor.ink
                cat.strokeColor = PaletteUIColor.ink
                cat.position = CGPoint(x: 0, y: 0)
                vignette.addChild(cat)
                let head = SKShapeNode(circleOfRadius: 11)
                head.fillColor = PaletteUIColor.ink
                head.strokeColor = PaletteUIColor.ink
                head.position = CGPoint(x: 22, y: 8)
                vignette.addChild(head)
                let tail = SKShapeNode(ellipseOf: CGSize(width: 30, height: 9))
                tail.fillColor = PaletteUIColor.ink
                tail.strokeColor = PaletteUIColor.ink
                tail.position = CGPoint(x: -30, y: 13)
                vignette.addChild(tail)
            }
            scene.addChild(vignette)
        }
    }

    private static func addMiniPerson(in parent: SKNode, at point: CGPoint, clothing: SKColor) {
        let body = SKShapeNode(rectOf: CGSize(width: 18, height: 28), cornerRadius: 6)
        body.fillColor = clothing
        body.strokeColor = PaletteUIColor.ink
        body.lineWidth = 2
        body.position = CGPoint(x: point.x, y: point.y - 8)
        parent.addChild(body)
        let head = SKShapeNode(circleOfRadius: 9)
        head.fillColor = SKColor(red: 0.77, green: 0.62, blue: 0.48, alpha: 1)
        head.strokeColor = PaletteUIColor.ink
        head.lineWidth = 2
        head.position = CGPoint(x: point.x, y: point.y + 12)
        parent.addChild(head)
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
            .fadeAlpha(to: 0.35, duration: 0.6),
            .fadeAlpha(to: 0.9, duration: 0.6)
        ])), withKey: "clueGlow")
        scene.addChild(glow)
        let sparkle = WeatherSystem.makeSparkles()
        sparkle.position = point
        sparkle.zPosition = 9
        sparkle.name = "\(name)_sparkle"
        scene.addChild(sparkle)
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
            .fadeAlpha(to: 0.35, duration: 0.6),
            .fadeAlpha(to: 0.9, duration: 0.6)
        ])), withKey: "clueGlow")
        ahMa.addChild(glow)
        let sparkle = WeatherSystem.makeSparkles()
        sparkle.position = CGPoint(x: 0, y: -12)
        sparkle.zPosition = 3
        sparkle.name = "clue_belly_glow_sparkle"
        ahMa.addChild(sparkle)

        let hand = SKShapeNode(circleOfRadius: 8)
        hand.fillColor = SKColor(red: 0.77, green: 0.62, blue: 0.48, alpha: 1)
        hand.strokeColor = PaletteUIColor.ink
        hand.lineWidth = 2
        hand.position = CGPoint(x: 21, y: -6)
        hand.zPosition = 4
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

enum PaletteUIColor {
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
    static let sky = SKColor(red: 0.75, green: 0.85, blue: 0.93, alpha: 1)
    static let nightSky = SKColor(red: 0.12, green: 0.13, blue: 0.25, alpha: 1)
    static let fluorescent = SKColor(red: 0.91, green: 0.957, blue: 1, alpha: 1)
    static let hdbCream = SKColor(red: 0.95, green: 0.91, blue: 0.82, alpha: 1)
    static let hdbShade = SKColor(red: 0.89, green: 0.82, blue: 0.69, alpha: 1)
    static let terrazzo = SKColor(red: 0.81, green: 0.78, blue: 0.74, alpha: 1)
    static let terrazzoFleck = SKColor(red: 0.55, green: 0.51, blue: 0.47, alpha: 1)
    static let rattan = SKColor(red: 0.78, green: 0.61, blue: 0.37, alpha: 1)
    static let red = SKColor(red: 0.78, green: 0.20, blue: 0.17, alpha: 1)
    static let sodium = SKColor(red: 0.95, green: 0.65, blue: 0.35, alpha: 1)
}
