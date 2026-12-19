import Combine
import Foundation
import GameController
import SpriteKit

@MainActor
final class WorldScene: SKScene {
    weak var gameState: GameState?
    var player: CharacterNode?
    var onPlayerArrival: ((ZoneID, ZoneID, Int) -> Void)?
    var systemReduceMotion = false
    private var cameraRig = CameraRig()
    private let mainCamera = SKCameraNode()
    private var cameraZoom: CGFloat = 1
    private var rainNear: SKEmitterNode?
    private var rainFar: SKEmitterNode?
    private var lightingTint: SKSpriteNode?
    private var previousTime: TimeInterval = 0
    private(set) var currentZone: ZoneID = .busStop
    private var worldAudioActive = false
    private var facing: CGFloat = 1
    private var lastNPCUpdateHour = -1
    private var lastWeatherState: WeatherState?
    private var lastDuskState = false
    private var destinationMarker: SKNode?
    private var markerDestinationZone: ZoneID?
    private var leftWasPressed = false
    private var rightWasPressed = false
    private var liftRideDestination: ZoneID?
    private var liftRideCanSkip = false
    private var liftRideCompletion: (() -> Void)?
    private var waitingForZone: ZoneID?
    private var waitingCompletion: (() -> Void)?
    private let musicDirector = MusicDirector()

    init(state: GameState) {
        gameState = state
        super.init(size: CGSize(width: 1024, height: 768))
        scaleMode = .resizeFill
        anchorPoint = .zero
        backgroundColor = LightingSystem.skyColor(hour: state.worldHour)
        camera = mainCamera
        addChild(mainCamera)
        cameraRig.camera = mainCamera
        cameraRig.reduceMotion = state.save.settings.reduceMotionOverride
        WorldBuilder.build(in: self)
        updateCameraLayout()
        let farRain = WeatherSystem.makeRain(speed: 220, alpha: 0.10, length: 12, spread: 1500)
        farRain.position = CGPoint(x: 0, y: 470)
        farRain.particleZPosition = 14
        rainFar = farRain
        mainCamera.addChild(farRain)
        let nearRain = WeatherSystem.makeRain(speed: 560, alpha: 0.24, length: 14, spread: 1600)
        nearRain.position = CGPoint(x: 0, y: 530)
        nearRain.particleZPosition = 60
        rainNear = nearRain
        mainCamera.addChild(nearRain)
        let tint = SKSpriteNode(color: .black, size: size)
        tint.alpha = 0
        tint.zPosition = 50
        tint.name = "time_of_day_tint"
        lightingTint = tint
        mainCamera.addChild(tint)
        updateWeather(state.weather)
        updateLighting(hour: state.worldHour)
        if let player { mainCamera.position = player.position }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        updateCameraLayout()
    }

    override func update(_ currentTime: TimeInterval) {
        let delta = previousTime == 0 ? 0 : currentTime - previousTime
        previousTime = currentTime
        guard let player else { return }
        cameraRig.reduceMotion = systemReduceMotion || (gameState?.save.settings.reduceMotionOverride ?? false)
        cameraRig.follow(player.position, facing: facing, delta: delta)
        updateParallax()
        updateClueProximity()
        pollController()
    }

    func move(to zone: ZoneID) {
        guard let player else { return }
        setCameraFocus(for: zone)
        if liftRideDestination != nil {
            if liftRideCanSkip { finishActiveLiftRide() }
            return
        }
        player.removeAction(forKey: "walk")
        player.removeAction(forKey: "liftRide")
        player.alpha = 1
        let path = Pathfinder.route(from: currentZone, to: zone)
        guard path.count > 1 else { return }
        showDestinationMarker(for: zone)
        facing = WorldMap.segments[zone]!.x >= player.position.x ? 1 : -1
        if path.count > 1, let first = path.first, let next = path.dropFirst().first,
           WorldMap.portals.contains(where: { $0.isLift && (($0.from == first && $0.to == next) || ($0.to == first && $0.from == next)) }) {
            performLiftRide(to: next) { [weak self] in self?.walk(path: Array(path.dropFirst(2)), index: 0) }
        } else {
            walk(path: Array(path.dropFirst()), index: 0)
        }
        if worldAudioActive, let gameState {
            AudioDirector.shared.startAmbience(zone: zone, weather: gameState.weather, hour: gameState.worldHour, settings: gameState.save.settings)
        }
        gameState?.toast = "Siti is walking to \(zone.displayName)."
    }

    private func walk(path: [ZoneID], index: Int) {
        guard index < path.count, let player, let segment = WorldMap.segments[path[index]] else { return }
        let nextIsLift = index + 1 < path.count && ((segment.zone == .liftL1 && path[index + 1] == .liftL7)
            || (segment.zone == .liftL7 && path[index + 1] == .liftL1))
        if nextIsLift,
           index + 1 < path.count,
           (path[index + 1] == .liftL7 || path[index + 1] == .liftL1) {
            player.walk(to: CGPoint(x: segment.x, y: segment.y + 52)) { [weak self] in
                guard let self else { return }
                self.didArrive(at: segment.zone)
                self.performLiftRide(to: path[index + 1]) { self.walk(path: path, index: index + 2) }
            }
            return
        }
        player.walk(to: CGPoint(x: segment.x, y: segment.y + 52)) { [weak self] in
            guard let self else { return }
            self.didArrive(at: segment.zone)
            self.walk(path: path, index: index + 1)
        }
    }

    private func performLiftRide(to zone: ZoneID, completion: @escaping () -> Void) {
        guard let player, let destination = WorldMap.segments[zone] else { completion(); return }
        AudioDirector.shared.playLiftDing()
        gameState?.soundCue = "Lift bell"
        let seen = gameState?.save.flags.contains("liftRideSeen") == true
        let car = childNode(withName: "lift_car")
        let shaftStart = CGPoint(x: 1900, y: player.position.y)
        let shaftEnd = CGPoint(x: 1900, y: destination.y + 52)
        car?.position = shaftStart
        guard !systemReduceMotion, gameState?.save.settings.reduceMotionOverride != true else {
            player.position = CGPoint(x: destination.x, y: destination.y + 52)
            car?.position = shaftEnd
            didArrive(at: zone)
            completion()
            return
        }
        if !seen { gameState?.save.flags.insert("liftRideSeen") }
        liftRideDestination = zone
        liftRideCanSkip = seen
        liftRideCompletion = completion
        let duration: TimeInterval = seen ? 1.5 : 6
        let enterCar = SKAction.move(to: shaftStart, duration: 0.25)
        let ride = SKAction.move(to: shaftEnd, duration: duration)
        ride.timingMode = .easeInEaseOut
        let exitCar = SKAction.move(to: CGPoint(x: destination.x, y: destination.y + 52), duration: 0.35)
        let carRide = SKAction.move(to: shaftEnd, duration: duration)
        carRide.timingMode = .easeInEaseOut
        let hideInsideCar = SKAction.run { player.zPosition = 9 }
        let stepOut = SKAction.run { player.zPosition = 20 }
        let complete = SKAction.run { [weak self] in self?.completeLiftRide(to: zone) }
        player.run(.sequence([enterCar, hideInsideCar, ride, exitCar, stepOut, complete]), withKey: "liftRide")
        car?.run(.sequence([.move(to: shaftStart, duration: 0.25), carRide]), withKey: "liftCar")
    }

    private func finishActiveLiftRide() {
        guard let zone = liftRideDestination,
              let destination = WorldMap.segments[zone],
              let player else { return }
        player.removeAction(forKey: "liftRide")
        player.position = CGPoint(x: destination.x, y: destination.y + 52)
        player.zPosition = 20
        player.alpha = 1
        if let car = childNode(withName: "lift_car") {
            car.removeAction(forKey: "liftCar")
            car.position = CGPoint(x: 1900, y: destination.y + 52)
        }
        completeLiftRide(to: zone)
    }

    private func completeLiftRide(to zone: ZoneID) {
        didArrive(at: zone)
        liftRideDestination = nil
        liftRideCanSkip = false
        let completion = liftRideCompletion
        liftRideCompletion = nil
        completion?()
    }

    func goTo(_ zone: ZoneID) { move(to: zone) }

    func waitPlayerAt(_ zone: ZoneID, completion: (() -> Void)? = nil) {
        guard currentZone != zone else { completion?(); return }
        waitingForZone = zone
        waitingCompletion = completion
        move(to: zone)
    }

    private func didArrive(at zone: ZoneID) {
        let previousZone = currentZone
        let beatIndex = gameState?.save.prologueBeat ?? -1
        currentZone = zone
        if waitingForZone == zone {
            let completion = waitingCompletion
            waitingForZone = nil
            waitingCompletion = nil
            completion?()
        }
        if zone == markerDestinationZone, let destinationMarker {
            destinationMarker.removeAction(forKey: "arrivalFade")
            destinationMarker.run(.sequence([.fadeOut(withDuration: 0.32), .removeFromParent()]), withKey: "arrivalFade")
            self.destinationMarker = nil
            markerDestinationZone = nil
        }
        onPlayerArrival?(zone, previousZone, beatIndex)
    }

    func handleWorldTap(at point: CGPoint) {
        showTapRipple(at: point)
        AudioDirector.shared.playClick()
        Haptics.light()
        if gameState?.save.prologueCompleted == false,
           gameState?.save.prologueBeat == 4,
           currentZone == .kitchen {
            let bowl = childNode(withName: "bowl")
            if let bowl, hypot(bowl.position.x - point.x, bowl.position.y - point.y) < 58 {
                if let clue = Clues.all.first(where: { $0.id == "cl_bowl" }) {
                    animateClueCard(from: bowl.position)
                    AudioDirector.shared.playCardPickup()
                    gameState?.collectClue(clue)
                }
                return
            }
            if let ahma = childNode(withName: "npc_ahma_kitchen"),
               hypot(ahma.position.x - point.x, ahma.position.y - point.y) < 72 {
                if let clue = Clues.all.first(where: { $0.id == "cl_belly" }) {
                    animateClueCard(from: ahma.position)
                    AudioDirector.shared.playCardPickup()
                    gameState?.collectClue(clue)
                }
                return
            }
        }
        let nearest = WorldMap.segments.values.min { a, b in
            hypot(a.x - point.x, a.y - point.y) < hypot(b.x - point.x, b.y - point.y)
        }
        if let nearest { move(to: nearest.zone) }
    }

    private func updateParallax() {
        let x = mainCamera.position.x
        childNode(withName: "parallax_far")?.position.x = x * 0.85
        childNode(withName: "parallax_mid")?.position.x = x * 0.60
        childNode(withName: "parallax_foreground")?.position.x = x * -0.15
    }

    private func updateClueProximity() {
        let active = gameState?.save.prologueCompleted == false && gameState?.save.prologueBeat == 4 && currentZone == .kitchen
        for name in ["clue_bowl_glow_sparkle", "clue_belly_glow_sparkle"] {
            guard let emitter = childNode(withName: name) as? SKEmitterNode else { continue }
            guard active, let player else { emitter.particleBirthRate = 0; continue }
            let point = convert(CGPoint.zero, from: emitter)
            emitter.particleBirthRate = hypot(point.x - player.position.x, point.y - player.position.y) < 150 ? 8 : 0
        }
    }

    private func showTapRipple(at point: CGPoint) {
        let ring = SKShapeNode(circleOfRadius: 16)
        ring.fillColor = .clear
        ring.strokeColor = PaletteUIColor.fluorescent.withAlphaComponent(0.9)
        ring.lineWidth = 3
        ring.position = point
        ring.zPosition = 90
        ring.name = "tap_ripple"
        addChild(ring)
        let reduced = systemReduceMotion || gameState?.save.settings.reduceMotionOverride == true
        let feedback = reduced
            ? SKAction.fadeOut(withDuration: 0.15)
            : SKAction.group([.scale(to: 2.8, duration: 0.38), .fadeOut(withDuration: 0.38)])
        ring.run(.sequence([feedback, .removeFromParent()]))
    }

    private func showDestinationMarker(for zone: ZoneID) {
        guard let segment = WorldMap.segments[zone] else { return }
        destinationMarker?.removeFromParent()
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -10, y: 0))
        path.addLine(to: CGPoint(x: 0, y: 15))
        path.addLine(to: CGPoint(x: 10, y: 0))
        path.closeSubpath()
        let marker = SKShapeNode(path: path)
        marker.fillColor = PaletteUIColor.butter
        marker.strokeColor = PaletteUIColor.ink
        marker.lineWidth = 2
        marker.position = CGPoint(x: segment.x, y: segment.y + 112)
        marker.zPosition = 95
        marker.alpha = 0
        marker.name = "destination_marker"
        addChild(marker)
        let reduced = systemReduceMotion || gameState?.save.settings.reduceMotionOverride == true
        marker.run(.fadeIn(withDuration: reduced ? 0.15 : 0.14))
        if !reduced {
            marker.run(.repeatForever(.sequence([.moveBy(x: 0, y: 5, duration: 0.36), .moveBy(x: 0, y: -5, duration: 0.36)])), withKey: "markerBob")
        }
        destinationMarker = marker
        markerDestinationZone = zone
    }

    private func animateClueCard(from point: CGPoint) {
        let card = SKShapeNode(rectOf: CGSize(width: 46, height: 58), cornerRadius: 6)
        card.fillColor = PaletteUIColor.paper
        card.strokeColor = PaletteUIColor.ink
        card.lineWidth = 2
        card.position = mainCamera.convert(point, from: self)
        card.zPosition = 120
        card.name = "clue_card_flight"
        let mark = SKShapeNode(circleOfRadius: 7)
        mark.fillColor = PaletteUIColor.red
        mark.strokeColor = .clear
        mark.position = CGPoint(x: 0, y: 10)
        card.addChild(mark)
        mainCamera.addChild(card)
        let target = CGPoint(x: 0, y: -size.height * 0.32 / mainCamera.yScale)
        let reduced = systemReduceMotion || gameState?.save.settings.reduceMotionOverride == true
        if reduced {
            card.run(.sequence([.wait(forDuration: 0.15), .fadeOut(withDuration: 0.15), .removeFromParent()]))
            return
        }
        let path = CGMutablePath()
        path.move(to: card.position)
        path.addQuadCurve(to: target, control: CGPoint(x: card.position.x * 0.5, y: max(card.position.y, target.y) + 100))
        let flight = SKAction.follow(path, asOffset: false, orientToPath: false, duration: 0.5)
        card.run(.sequence([
            .group([flight, .scale(to: 0.42, duration: 0.5), .fadeOut(withDuration: 0.5)]),
            .removeFromParent()
        ]))
    }

    private func setCameraFocus(for zone: ZoneID) {
        let isPrologueFlat = gameState?.save.prologueCompleted == false
            && [.corridor, .kitchen, .livingRoom, .bedroom].contains(zone)
        cameraZoom = isPrologueFlat ? 1.35 : 1
        cameraRig.lookAhead = isPrologueFlat ? 320 : 80
        updateCameraLayout(animated: true)
    }

    func beginDialogueFocus() {
        let isFlat = !((gameState?.save.prologueCompleted) ?? true)
            && [.corridor, .kitchen, .livingRoom, .bedroom].contains(currentZone)
        cameraZoom = isFlat ? 1.35 : 1.12
        cameraRig.lookAhead = isFlat ? 320 : 120
        updateCameraLayout(animated: true)
    }

    func endDialogueFocus() {
        cameraZoom = 1
        cameraRig.lookAhead = 80
        updateCameraLayout(animated: true)
    }

    private func updateCameraLayout(animated: Bool = false) {
        guard size.height > 0 else { return }
        let scale = size.height / Tuning.worldHeight / cameraZoom
        let reduced = systemReduceMotion || (gameState?.save.settings.reduceMotionOverride ?? false)
        if animated && !reduced {
            mainCamera.removeAction(forKey: "cameraZoom")
            mainCamera.run(.scale(to: scale, duration: 0.48), withKey: "cameraZoom")
        } else {
            mainCamera.removeAction(forKey: "cameraZoom")
            mainCamera.setScale(scale)
        }
        let halfVisibleWidth = size.width * mainCamera.xScale / 2
        cameraRig.minimumX = halfVisibleWidth
        cameraRig.maximumX = max(halfVisibleWidth, Tuning.worldWidth - halfVisibleWidth)
        lightingTint?.size = CGSize(width: size.width / mainCamera.xScale + 60, height: size.height / mainCamera.yScale + 60)
    }

    func moveRelative(_ direction: Int) {
        let order: [ZoneID] = [.busStop, .walkway, .voidDeck, .liftL1, .liftL7, .corridor, .kitchen, .livingRoom, .bedroom, .kopitiam]
        guard let index = order.firstIndex(of: currentZone) else { return }
        let next = min(max(index + direction, 0), order.count - 1)
        move(to: order[next])
    }

    func stopAudio() {
        worldAudioActive = false
        musicDirector.stop()
        AudioDirector.shared.stopWorldAudio()
    }

    func resumeAudio() {
        guard let gameState else { return }
        worldAudioActive = true
        AudioDirector.shared.startAmbience(zone: currentZone, weather: gameState.weather, hour: gameState.worldHour, settings: gameState.save.settings)
        musicDirector.start(state: gameState)
    }

    private func pollController() {
        guard let pad = GCController.controllers().first?.extendedGamepad else { return }
        let left = pad.dpad.left.isPressed
        let right = pad.dpad.right.isPressed
        if left && !leftWasPressed { moveRelative(-1) }
        if right && !rightWasPressed { moveRelative(1) }
        leftWasPressed = left
        rightWasPressed = right
    }

    func updateWeather(_ weather: WeatherState) {
        let rate = WeatherSystem.birthRate(for: weather)
        rainNear?.particleBirthRate = rate * 0.82
        rainFar?.particleBirthRate = rate * 0.48
        if let splashes = childNode(withName: "rain_splashes") as? SKEmitterNode {
            splashes.particleBirthRate = weather == .storm ? 38 : (weather == .clearing ? 15 : 0)
        }
        if let drips = childNode(withName: "roof_drips") as? SKEmitterNode {
            drips.particleBirthRate = weather == .clearing ? 11 : 0
        }
        let puddleAlpha: CGFloat = weather == .storm ? 0.82 : (weather == .clearing ? 0.50 : 0)
        enumerateChildNodes(withName: "puddle_*") { node, _ in
            node.removeAction(forKey: "puddleFade")
            node.run(.fadeAlpha(to: puddleAlpha, duration: 0.8), withKey: "puddleFade")
        }
        if weather == .storm, lastWeatherState != .storm {
            AudioDirector.shared.playThunder()
            showThunderFlash()
            gameState?.soundCue = "Thunder · storm"
        }
        lastWeatherState = weather
        enumerateChildNodes(withName: "laundry_*") { node, _ in node.speed = weather == .storm ? 1.8 : 1 }
        if worldAudioActive, let gameState {
            AudioDirector.shared.startAmbience(zone: currentZone, weather: weather, hour: gameState.worldHour, settings: gameState.save.settings)
        }
    }

    func updateTime(hour: Double) {
        backgroundColor = LightingSystem.skyColor(hour: hour)
        updateLighting(hour: hour)
        if worldAudioActive, let gameState {
            AudioDirector.shared.startAmbience(zone: currentZone, weather: gameState.weather, hour: hour, settings: gameState.save.settings)
        }
    }

    private func showThunderFlash() {
        let reduced = systemReduceMotion || gameState?.save.settings.reduceMotionOverride == true
        let flash = SKSpriteNode(color: .white, size: CGSize(width: 1500, height: 1000))
        flash.position = .zero
        flash.zPosition = 100
        flash.alpha = 0
        mainCamera.addChild(flash)
        let peak: CGFloat = reduced ? 0.08 : 0.22
        flash.run(.sequence([.fadeAlpha(to: peak, duration: reduced ? 0.18 : 0.14), .wait(forDuration: 0.04), .fadeOut(withDuration: 0.32), .removeFromParent()]))
    }

    func updateLighting(hour: Double) {
        let sky = childNode(withName: "sky") as? SKSpriteNode
        let tint = LightingSystem.skyColor(hour: hour)
        backgroundColor = tint
        if systemReduceMotion || gameState?.save.settings.reduceMotionOverride == true {
            sky?.removeAllActions()
            sky?.color = tint
            sky?.colorBlendFactor = 0.5
        } else {
            sky?.run(.colorize(with: tint, colorBlendFactor: 0.5, duration: 0.6))
        }
        let night = LightingSystem.isNight(hour)
        let dusk = hour >= 17.5 && hour < 19
        if dusk && !lastDuskState {
            let windows = children.filter { $0.name?.hasPrefix("window_") == true }.sorted {
                if $0.position.y == $1.position.y { return $0.position.x < $1.position.x }
                return $0.position.y < $1.position.y
            }
            let glows = children.filter { $0.name?.hasPrefix("windowGlow_") == true }
            for (index, pane) in windows.enumerated() {
                let delay = 4 * Double(index) / Double(max(1, windows.count))
                pane.removeAllActions()
                pane.alpha = 0.72
                pane.run(.sequence([
                    .wait(forDuration: delay),
                    .run { [weak pane] in
                        (pane as? SKShapeNode)?.fillColor = PaletteUIColor.butter
                    },
                    .fadeAlpha(to: 1, duration: 0.18)
                ]), withKey: "duskLight")
                if let glow = glows.first(where: { $0.name == "windowGlow_\(pane.name?.dropFirst("window_".count) ?? "")" }) {
                    glow.removeAllActions()
                    glow.run(.sequence([.wait(forDuration: delay), .fadeAlpha(to: 0.34, duration: 0.22)]), withKey: "duskGlow")
                }
            }
        } else if !dusk {
            enumerateChildNodes(withName: "window_*") { node, _ in
                (node as? SKShapeNode)?.fillColor = night ? PaletteUIColor.butter : PaletteUIColor.teal
                node.alpha = night ? 0.96 : 0.72
                node.removeAction(forKey: "duskLight")
            }
            enumerateChildNodes(withName: "windowGlow_*") { node, _ in
                node.removeAction(forKey: "duskGlow")
                node.alpha = night ? 0.28 : 0
            }
        }
        lastDuskState = dusk
        if let lightingTint {
            let target: CGFloat = night ? 0.16 : (hour >= 17 && hour < 19.5 ? 0.06 : 0)
            let action = SKAction.fadeAlpha(to: target, duration: systemReduceMotion ? 0.15 : 0.65)
            lightingTint.run(action, withKey: "timeTint")
        }
        let pool = childNode(withName: "ceiling_lamp_pool")
        pool?.alpha = night ? 0.9 : 0
        let lampGlow = childNode(withName: "altar_lamp_glow")
        lampGlow?.alpha = night ? 0.34 : 0.15
        childNode(withName: "window_moonlight")?.alpha = night ? 0.7 : 0
        (childNode(withName: "flat_window_sky") as? SKSpriteNode)?.color = night ? PaletteUIColor.nightSky : PaletteUIColor.sky
        childNode(withName: "dawn_bird")?.isHidden = !(hour >= 5 && hour < 8)
        updateNPCs(hour: hour)
    }

    private func updateNPCs(hour: Double) {
        let wholeHour = Int(hour)
        guard wholeHour != lastNPCUpdateHour else { return }
        lastNPCUpdateHour = wholeHour
        childNode(withName: "npc_uncleLim")?.isHidden = NPCDirector.activity(for: hour, npc: "uncleLim") != .chess
        childNode(withName: "npc_aunties")?.isHidden = NPCDirector.activity(for: hour, npc: "aunties") != .taichi
        childNode(withName: "npc_aunties_2")?.isHidden = NPCDirector.activity(for: hour, npc: "aunties") != .taichi
        childNode(withName: "npc_ahHuat")?.isHidden = NPCDirector.activity(for: hour, npc: "ahHuat") != .wokToss
        let sleeping = hour < 6 || hour >= 20
        childNode(withName: "npc_ahma_kitchen")?.isHidden = sleeping
        childNode(withName: "npc_ahma_bedroom")?.isHidden = !sleeping
        childNode(withName: "rainTree")?.speed = gameState?.weather == .storm ? 1.8 : 1
    }

    func updateMemories(_ memories: [MemoryRecord]) {
        enumerateChildNodes(withName: "memoryFrame_*") { node, _ in node.removeFromParent() }
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Memories", isDirectory: true)
        for (index, memory) in memories.prefix(5).enumerated() {
            let photo = memory.photoFilename.flatMap { Platform.texture(contentsOfFile: folder.appendingPathComponent($0).path) }
            let frameColor = SKColor(red: 0.97, green: 0.89, blue: 0.63, alpha: 1)
            let texture = photo ?? ArtFactory.texture(name: "memory_frame", color: frameColor, size: CGSize(width: 118, height: 90))
            let frame = SKSpriteNode(texture: texture, color: frameColor, size: CGSize(width: 118, height: 90))
            frame.position = CGPoint(x: 3140 + CGFloat(index) * 125, y: 820)
            frame.zPosition = 5
            frame.name = "memoryFrame_\(memory.id)"
            if photo == nil { frame.colorBlendFactor = 0.8 }
            addChild(frame)
        }
    }

    func updateGarden(_ plants: [Plant]) {
        enumerateChildNodes(withName: "garden_*") { node, _ in node.removeFromParent() }
        for index in 0..<max(2, min(plants.count, 5)) {
            let growth = plants.indices.contains(index) ? plants[index].growth : 0
            let x = 2400 + CGFloat(index) * 68
            let pot = SKShapeNode(rectOf: CGSize(width: 42, height: 32), cornerRadius: 5)
            pot.fillColor = SKColor(red: 0.72, green: 0.37, blue: 0.25, alpha: 1)
            pot.strokeColor = SKColor(red: 0.17, green: 0.16, blue: 0.20, alpha: 1)
            pot.lineWidth = 3
            pot.position = CGPoint(x: x, y: 590)
            pot.zPosition = 7
            pot.name = "garden_pot_\(index)"
            addChild(pot)
            for leaf in 0..<(min(max(growth, 0), 4) + 1) {
                let blade = SKShapeNode(ellipseOf: CGSize(width: 14, height: 28))
                blade.fillColor = SKColor(red: 0.24, green: 0.56, blue: 0.37, alpha: 1)
                blade.strokeColor = SKColor(red: 0.17, green: 0.16, blue: 0.20, alpha: 1)
                blade.lineWidth = 2
                blade.position = CGPoint(x: x + CGFloat((leaf % 2) * 12 - 6), y: 610 + CGFloat(leaf / 2) * 8)
                blade.zPosition = 8
                blade.name = "garden_leaf_\(index)_\(leaf)"
                addChild(blade)
            }
        }
    }

    func updateBreakfastStreak(_ streak: Int) {
        enumerateChildNodes(withName: "breakfastCup_*") { node, _ in node.removeFromParent() }
        for index in 0..<7 {
            let cup = SKNode()
            cup.name = "breakfastCup_\(index)"
            cup.position = CGPoint(x: 2825 + CGFloat(index) * 38, y: 773)
            cup.zPosition = 7
            let fill = index < min(max(streak, 0), 7)
                ? SKColor(red: 0.71, green: 0.32, blue: 0.23, alpha: 1)
                : SKColor(red: 0.85, green: 0.82, blue: 0.75, alpha: 1)
            let handle = SKShapeNode(ellipseOf: CGSize(width: 13, height: 14))
            handle.fillColor = fill
            handle.strokeColor = SKColor(red: 0.17, green: 0.16, blue: 0.20, alpha: 1)
            handle.lineWidth = 2
            handle.position = CGPoint(x: 11, y: 0)
            cup.addChild(handle)
            let body = SKShapeNode(rectOf: CGSize(width: 23, height: 26), cornerRadius: 4)
            body.fillColor = fill
            body.strokeColor = SKColor(red: 0.17, green: 0.16, blue: 0.20, alpha: 1)
            body.lineWidth = 2
            cup.addChild(body)
            let coffee = SKShapeNode(ellipseOf: CGSize(width: 19, height: 5))
            coffee.fillColor = SKColor(red: 0.29, green: 0.18, blue: 0.12, alpha: 1)
            coffee.strokeColor = .clear
            coffee.position = CGPoint(x: 0, y: 12)
            cup.addChild(coffee)
            addChild(cup)
        }
    }

    func playMemoryFlashback() {
        let overlay = SKNode()
        overlay.name = "memoryFlashback"
        overlay.zPosition = 200
        let card = SKShapeNode(rectOf: CGSize(width: 900, height: 430), cornerRadius: 26)
        card.fillColor = SKColor(red: 0.83, green: 0.67, blue: 0.43, alpha: 0.97)
        card.strokeColor = SKColor(red: 0.25, green: 0.19, blue: 0.13, alpha: 1)
        card.lineWidth = 6
        overlay.addChild(card)
        let counter = SKShapeNode(rectOf: CGSize(width: 540, height: 70), cornerRadius: 10)
        counter.fillColor = SKColor(red: 0.35, green: 0.22, blue: 0.13, alpha: 1)
        counter.strokeColor = .clear
        counter.position = CGPoint(x: 0, y: -80)
        overlay.addChild(counter)
        let wok = SKShapeNode(ellipseOf: CGSize(width: 95, height: 44))
        wok.fillColor = SKColor(red: 0.18, green: 0.16, blue: 0.14, alpha: 1)
        wok.strokeColor = SKColor(red: 0.25, green: 0.19, blue: 0.13, alpha: 1)
        wok.lineWidth = 4
        wok.position = CGPoint(x: 0, y: -27)
        overlay.addChild(wok)
        let customerPositions: [CGFloat] = [-250, -125, 125, 250]
        for (index, x) in customerPositions.enumerated() {
            let customer = SKShapeNode(ellipseOf: CGSize(width: 50, height: 64))
            customer.fillColor = index.isMultiple(of: 2)
                ? SKColor(red: 0.49, green: 0.31, blue: 0.2, alpha: 1)
                : SKColor(red: 0.67, green: 0.43, blue: 0.27, alpha: 1)
            customer.strokeColor = SKColor(red: 0.25, green: 0.19, blue: 0.13, alpha: 1)
            customer.lineWidth = 3
            customer.position = CGPoint(x: x, y: -12)
            overlay.addChild(customer)
        }
        let memory = SKLabelNode(text: "1968 · Ah Ma's kway teow stall")
        memory.fontName = "AvenirNext-Bold"
        memory.fontSize = 32
        memory.fontColor = SKColor(red: 0.25, green: 0.19, blue: 0.13, alpha: 1)
        memory.position = CGPoint(x: 0, y: 130)
        overlay.addChild(memory)
        mainCamera.addChild(overlay)
        if systemReduceMotion || gameState?.save.settings.reduceMotionOverride == true {
            overlay.run(.sequence([.wait(forDuration: 1.4), .removeFromParent()]))
        } else {
            overlay.alpha = 0
            overlay.run(.sequence([.fadeAlpha(to: 1, duration: 0.45), .wait(forDuration: 1.7), .fadeOut(withDuration: 0.45), .removeFromParent()]))
        }
    }
}

@MainActor
final class SceneHolder: ObservableObject {
    let scene: WorldScene
    init(state: GameState) { scene = WorldScene(state: state) }
}
