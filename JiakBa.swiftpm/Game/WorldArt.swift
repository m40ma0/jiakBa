import Foundation
import SpriteKit

@MainActor
enum WorldArt {
    // MARK: - Parallax layers

    static func buildParallaxLayers(in scene: WorldScene) {
        let far = SKNode()
        far.name = "parallax_far"
        far.zPosition = -80
        for index in 0..<20 {
            let height = CGFloat(430 + (index * 83 % 510))
            let width = CGFloat(220 + (index * 47 % 180))
            let block = SKShapeNode(rectOf: CGSize(width: width, height: height))
            block.fillColor = index.isMultiple(of: 2) ? PaletteUIColor.teal.withAlphaComponent(0.22) : PaletteUIColor.ink.withAlphaComponent(0.16)
            block.strokeColor = .clear
            block.position = CGPoint(x: CGFloat(index) * 340, y: height / 2 + 120)
            far.addChild(block)
            for window in 0..<3 where (index + window).isMultiple(of: 3) {
                let light = SKShapeNode(rectOf: CGSize(width: 13, height: 19), cornerRadius: 2)
                light.fillColor = PaletteUIColor.butter.withAlphaComponent(0.42)
                light.strokeColor = .clear
                light.position = CGPoint(x: -width / 4 + CGFloat(window) * 24, y: height * 0.28)
                block.addChild(light)
            }
        }
        let dawnBird = SKNode()
        dawnBird.name = "dawn_bird"
        dawnBird.position = CGPoint(x: 0, y: 1050)
        for offset in [-12.0, 0.0, 12.0] {
            let wing = SKShapeNode(path: wingPath(width: 30, height: 12))
            wing.strokeColor = PaletteUIColor.ink.withAlphaComponent(0.7)
            wing.lineWidth = 2
            wing.fillColor = .clear
            wing.position.x = offset
            dawnBird.addChild(wing)
        }
        dawnBird.run(SKAction.repeatForever(SKAction.sequence([
            .move(to: CGPoint(x: Tuning.worldWidth + 200, y: 1050), duration: 34),
            .move(to: CGPoint(x: -200, y: 1050), duration: 0.01)
        ])), withKey: "flight")
        far.addChild(dawnBird)
        scene.addChild(far)

        let middle = SKNode()
        middle.name = "parallax_mid"
        middle.zPosition = -65
        for index in 0..<9 {
            let x = CGFloat(index) * 710 + 250
            let trunk = SKShapeNode(rectOf: CGSize(width: 34, height: 150), cornerRadius: 10)
            trunk.fillColor = PaletteUIColor.wood
            trunk.strokeColor = PaletteUIColor.ink.withAlphaComponent(0.5)
            trunk.lineWidth = 2
            trunk.position = CGPoint(x: x, y: 200)
            middle.addChild(trunk)
            for leaf in 0..<4 {
                let crown = SKShapeNode(ellipseOf: CGSize(width: 100, height: 70))
                crown.fillColor = leaf.isMultiple(of: 2) ? PaletteUIColor.tree : PaletteUIColor.green
                crown.strokeColor = PaletteUIColor.ink.withAlphaComponent(0.5)
                crown.lineWidth = 2
                crown.position = CGPoint(x: x + CGFloat((leaf % 2) * 42 - 21), y: 285 + CGFloat(leaf / 2) * 33)
                middle.addChild(crown)
            }
        }
        scene.addChild(middle)
    }

    private static func wingPath(width: CGFloat, height: CGFloat) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -width / 2, y: height / 2))
        path.addQuadCurve(to: CGPoint(x: width / 2, y: height / 2), control: CGPoint(x: 0, y: -height / 2))
        path.addQuadCurve(to: CGPoint(x: -width / 2, y: height / 2), control: CGPoint(x: 0, y: height / 3))
        return path
    }

    // MARK: - HDB details

    static func addFacadeDetails(in scene: WorldScene) {
        let foreground = SKNode()
        foreground.name = "parallax_foreground"
        foreground.zPosition = 0
        foreground.alpha = 0.86
        scene.addChild(foreground)
        for floor in [1, 2, 4, 5, 7, 8, 10, 11] {
            let y = CGFloat(150 + floor * 168)
            let balcony = SKShapeNode(rectOf: CGSize(width: 1780, height: 15))
            balcony.fillColor = floor.isMultiple(of: 2) ? PaletteUIColor.peach : PaletteUIColor.mint
            balcony.strokeColor = PaletteUIColor.ink
            balcony.lineWidth = 2
            balcony.position = CGPoint(x: 2600, y: y - 12)
            balcony.zPosition = -17
            scene.addChild(balcony)
            let gate = SKNode()
            gate.name = "corridor_gate_\(floor)"
            gate.position = CGPoint(x: 1950 + CGFloat((floor * 3) % 5) * 250, y: y + 42)
            gate.zPosition = -8
            for bar in 0..<6 {
                let slat = SKShapeNode(rectOf: CGSize(width: 4, height: 78))
                slat.fillColor = PaletteUIColor.teal
                slat.strokeColor = PaletteUIColor.ink
                slat.lineWidth = 1.5
                slat.position.x = CGFloat(bar) * 14
                gate.addChild(slat)
            }
            let handle = SKShapeNode(circleOfRadius: 4)
            handle.fillColor = PaletteUIColor.rust
            handle.strokeColor = PaletteUIColor.ink
            handle.position = CGPoint(x: 74, y: 2)
            gate.addChild(handle)
            scene.addChild(gate)
        }

        let shoeRack = SKNode()
        shoeRack.name = "flat_shoe_rack"
        shoeRack.position = CGPoint(x: 2425, y: 594)
        shoeRack.zPosition = 12
        for shelf in 0..<3 {
            let plank = SKShapeNode(rectOf: CGSize(width: 82, height: 5))
            plank.fillColor = PaletteUIColor.wood
            plank.strokeColor = PaletteUIColor.ink
            plank.lineWidth = 1.5
            plank.position.y = CGFloat(shelf) * 23
            shoeRack.addChild(plank)
            for shoe in 0..<2 {
                let pair = SKShapeNode(ellipseOf: CGSize(width: 19, height: 8))
                pair.fillColor = shoe.isMultiple(of: 2) ? PaletteUIColor.rust : PaletteUIColor.teal
                pair.strokeColor = PaletteUIColor.ink
                pair.lineWidth = 1
                pair.position = CGPoint(x: -23 + CGFloat(shoe) * 38, y: CGFloat(shelf) * 23 + 7)
                shoeRack.addChild(pair)
            }
        }
        foreground.addChild(shoeRack)

        for index in 0..<3 {
            let x = CGFloat(3970 + index * 95)
            let pot = SKShapeNode(rectOf: CGSize(width: 36, height: 30), cornerRadius: 5)
            pot.fillColor = PaletteUIColor.rust
            pot.strokeColor = PaletteUIColor.ink
            pot.lineWidth = 2
            pot.position = CGPoint(x: x, y: 579)
            pot.zPosition = 13
            foreground.addChild(pot)
            for leaf in 0..<3 {
                let blade = SKShapeNode(ellipseOf: CGSize(width: 12, height: 30))
                blade.fillColor = PaletteUIColor.green
                blade.strokeColor = PaletteUIColor.ink
                blade.lineWidth = 1.5
                blade.position = CGPoint(x: x + CGFloat(leaf - 1) * 9, y: 600)
                blade.zPosition = 14
                foreground.addChild(blade)
            }
        }

        let foregroundRail = SKShapeNode(rectOf: CGSize(width: 2300, height: 11))
        foregroundRail.fillColor = PaletteUIColor.ink.withAlphaComponent(0.68)
        foregroundRail.strokeColor = .clear
        foregroundRail.position = CGPoint(x: 3150, y: 565)
        foregroundRail.zPosition = 18
        foregroundRail.alpha = 0.82
        foreground.addChild(foregroundRail)
    }

    // MARK: - Interior life

    static func addInteriorDetails(in scene: WorldScene) {
        let chair = SKNode()
        chair.name = "rattan_chair"
        chair.position = CGPoint(x: 3385, y: 586)
        chair.zPosition = 5
        let back = SKShapeNode(rect: CGRect(x: -30, y: 0, width: 60, height: 67), cornerRadius: 9)
        back.fillColor = PaletteUIColor.rattan
        back.strokeColor = PaletteUIColor.ink
        back.lineWidth = 2
        chair.addChild(back)
        for weave in 0..<5 {
            let line = SKShapeNode(rectOf: CGSize(width: 52, height: 2))
            line.fillColor = PaletteUIColor.butter
            line.strokeColor = .clear
            line.position.y = CGFloat(weave) * 12 + 8
            chair.addChild(line)
        }
        let seat = SKShapeNode(rectOf: CGSize(width: 67, height: 8))
        seat.fillColor = PaletteUIColor.rattan
        seat.strokeColor = PaletteUIColor.ink
        seat.position = CGPoint(x: 0, y: -5)
        chair.addChild(seat)
        for x in [-26.0, 26.0] {
            let leg = SKShapeNode(rectOf: CGSize(width: 6, height: 36))
            leg.fillColor = PaletteUIColor.rattan
            leg.strokeColor = PaletteUIColor.ink
            leg.position = CGPoint(x: x, y: -22)
            chair.addChild(leg)
        }
        scene.addChild(chair)

        let altarShelf = SKShapeNode(rectOf: CGSize(width: 76, height: 8))
        altarShelf.fillColor = PaletteUIColor.wood
        altarShelf.strokeColor = PaletteUIColor.ink
        altarShelf.position = CGPoint(x: 3540, y: 712)
        altarShelf.zPosition = 5
        scene.addChild(altarShelf)
        let redGlowSize = CGSize(width: 74, height: 74)
        let redLampGlow = SKSpriteNode(texture: ArtFactory.glowTexture(name: "altar-lamp", color: PaletteUIColor.red, size: redGlowSize), size: redGlowSize)
        redLampGlow.position = CGPoint(x: 3540, y: 739)
        redLampGlow.zPosition = 4
        redLampGlow.blendMode = .add
        redLampGlow.name = "altar_lamp_glow"
        redLampGlow.run(.repeatForever(.sequence([.fadeAlpha(to: 0.3, duration: 1.2), .fadeAlpha(to: 0.12, duration: 1.2)])), withKey: "lanternPulse")
        scene.addChild(redLampGlow)
        let lamp = SKShapeNode(ellipseOf: CGSize(width: 16, height: 24))
        lamp.fillColor = PaletteUIColor.red
        lamp.strokeColor = PaletteUIColor.ink
        lamp.position = CGPoint(x: 3540, y: 742)
        lamp.zPosition = 6
        scene.addChild(lamp)

        let tvScreen = SKShapeNode(rectOf: CGSize(width: 65, height: 42), cornerRadius: 3)
        tvScreen.fillColor = PaletteUIColor.fluorescent
        tvScreen.strokeColor = PaletteUIColor.ink
        tvScreen.lineWidth = 2
        tvScreen.position = CGPoint(x: 3430, y: 667)
        tvScreen.zPosition = 6
        tvScreen.name = "tv_flicker"
        tvScreen.run(.repeatForever(.sequence([.fadeAlpha(to: 0.72, duration: 0.22), .fadeAlpha(to: 1, duration: 0.31)])), withKey: "screenFlicker")
        scene.addChild(tvScreen)

        let fan = SKNode()
        fan.name = "ceiling_fan"
        fan.position = CGPoint(x: 3210, y: 677)
        fan.zPosition = 6
        for angle in 0..<4 {
            let blade = SKShapeNode(rect: CGRect(x: 0, y: 8, width: 10, height: 34), cornerRadius: 5)
            blade.fillColor = PaletteUIColor.mint
            blade.strokeColor = PaletteUIColor.ink
            blade.lineWidth = 1.5
            blade.zRotation = CGFloat(angle) * .pi / 2
            fan.addChild(blade)
        }
        fan.run(.repeatForever(.rotate(byAngle: .pi * 2, duration: 2.2)), withKey: "fanSpin")
        scene.addChild(fan)

        let dust = WeatherSystem.makeDustMotes()
        dust.position = CGPoint(x: 3380, y: 890)
        dust.zPosition = 8
        scene.addChild(dust)
        let steam = WeatherSystem.makeSteam()
        steam.position = CGPoint(x: 3010, y: 620)
        steam.zPosition = 9
        steam.name = "bowl_steam"
        scene.addChild(steam)
        let coffeeSteam = WeatherSystem.makeSteam()
        coffeeSteam.position = CGPoint(x: 4630, y: 210)
        coffeeSteam.zPosition = 8
        coffeeSteam.name = "kopi_steam"
        scene.addChild(coffeeSteam)
    }

    // MARK: - Weather dressing

    static func addWeatherDecor(in scene: WorldScene) {
        for x in [720.0, 1560.0, 2970.0, 4450.0, 5380.0] {
            let puddle = SKShapeNode(ellipseOf: CGSize(width: 160, height: 18))
            puddle.fillColor = PaletteUIColor.teal.withAlphaComponent(0.34)
            puddle.strokeColor = PaletteUIColor.fluorescent.withAlphaComponent(0.45)
            puddle.lineWidth = 2
            puddle.position = CGPoint(x: x, y: 67)
            puddle.zPosition = 4
            puddle.alpha = 0
            puddle.name = "puddle_\(Int(x))"
            scene.addChild(puddle)
        }
        let splashes = WeatherSystem.makeSplashes()
        splashes.position = CGPoint(x: Tuning.worldWidth / 2, y: 72)
        splashes.zPosition = 7
        splashes.name = "rain_splashes"
        scene.addChild(splashes)
        let drips = WeatherSystem.makeRoofDrips()
        drips.position = CGPoint(x: 2600, y: 2225)
        drips.zPosition = 12
        drips.name = "roof_drips"
        scene.addChild(drips)

        let leaves = WeatherSystem.makeFallingLeaves()
        leaves.position = CGPoint(x: 540, y: 330)
        leaves.zPosition = 15
        leaves.name = "falling_leaves"
        scene.addChild(leaves)
    }
}
