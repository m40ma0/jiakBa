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
    private var rain: SKEmitterNode?
    private var previousTime: TimeInterval = 0
    private(set) var currentZone: ZoneID = .busStop
    private var worldAudioActive = false
    private var facing: CGFloat = 1
    private var lastNPCUpdateHour = -1
    private var lastWeatherState: WeatherState?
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
        rain = WeatherSystem.makeRain()
        if let rain { rain.position = CGPoint(x: 0, y: 850); mainCamera.addChild(rain) }
        updateWeather(state.weather)
        updateLighting(hour: state.worldHour)
        if let player { mainCamera.position = player.position }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        updateCameraLayout()
    }

    private func updateCameraLayout() {
        guard size.height > 0 else { return }
        mainCamera.setScale(size.height / Tuning.worldHeight / cameraZoom)
        let halfVisibleWidth = size.width * mainCamera.xScale / 2
        cameraRig.minimumX = halfVisibleWidth
        cameraRig.maximumX = max(halfVisibleWidth, Tuning.worldWidth - halfVisibleWidth)
    }

    override func update(_ currentTime: TimeInterval) {
        let delta = previousTime == 0 ? 0 : currentTime - previousTime
        previousTime = currentTime
        guard let player else { return }
        cameraRig.reduceMotion = systemReduceMotion || (gameState?.save.settings.reduceMotionOverride ?? false)
        cameraRig.follow(player.position, facing: facing, delta: delta)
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
        onPlayerArrival?(zone, previousZone, beatIndex)
    }

    func handleWorldTap(at point: CGPoint) {
        if gameState?.save.prologueCompleted == false,
           gameState?.save.prologueBeat == 4,
           currentZone == .kitchen {
            let bowl = childNode(withName: "bowl")
            if let bowl, hypot(bowl.position.x - point.x, bowl.position.y - point.y) < 58 {
                if let clue = Clues.all.first(where: { $0.id == "cl_bowl" }) { gameState?.collectClue(clue) }
                return
            }
            if let ahma = childNode(withName: "npc_ahma_kitchen"),
               hypot(ahma.position.x - point.x, ahma.position.y - point.y) < 72 {
                if let clue = Clues.all.first(where: { $0.id == "cl_belly" }) { gameState?.collectClue(clue) }
                return
            }
        }
        let nearest = WorldMap.segments.values.min { a, b in
            hypot(a.x - point.x, a.y - point.y) < hypot(b.x - point.x, b.y - point.y)
        }
        if let nearest { move(to: nearest.zone) }
    }

    private func setCameraFocus(for zone: ZoneID) {
        let isPrologueFlat = gameState?.save.prologueCompleted == false
            && [.corridor, .kitchen, .livingRoom, .bedroom].contains(zone)
        cameraZoom = isPrologueFlat ? 1.35 : 1
        cameraRig.lookAhead = isPrologueFlat ? 320 : 80
        updateCameraLayout()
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
        rain?.particleBirthRate = WeatherSystem.birthRate(for: weather)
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
        let flash = SKSpriteNode(color: reduced ? .black : .white, size: CGSize(width: 1500, height: 1000))
        flash.position = .zero
        flash.zPosition = 100
        flash.alpha = 0
        mainCamera.addChild(flash)
        let peak: CGFloat = reduced ? 0.12 : 0.65
        flash.run(.sequence([.fadeAlpha(to: peak, duration: reduced ? 0.16 : 0.04), .wait(forDuration: 0.05), .fadeOut(withDuration: 0.24), .removeFromParent()]))
    }

    func updateLighting(hour: Double) {
        let sky = childNode(withName: "sky") as? SKSpriteNode
        let tint = LightingSystem.skyColor(hour: hour)
        if systemReduceMotion || gameState?.save.settings.reduceMotionOverride == true {
            sky?.removeAllActions()
            sky?.color = tint
            sky?.colorBlendFactor = 0.5
        } else {
            sky?.run(.colorize(with: tint, colorBlendFactor: 0.5, duration: 0.6))
        }
        let night = LightingSystem.isNight(hour)
        enumerateChildNodes(withName: "window_*") { node, _ in node.alpha = night ? 1 : 0.72 }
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
