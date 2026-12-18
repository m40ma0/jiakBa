import Foundation
import SpriteKit

struct Segment: Sendable {
    let zone: ZoneID
    let x: CGFloat
    let y: CGFloat
    let indoor: Bool
    let surface: String
}

struct Portal: Sendable {
    let from: ZoneID
    let to: ZoneID
    let isLift: Bool
}

enum WorldMap {
    static let segments: [ZoneID: Segment] = [
        .busStop: .init(zone: .busStop, x: 260, y: 70, indoor: false, surface: "wet"),
        .walkway: .init(zone: .walkway, x: 820, y: 70, indoor: false, surface: "concrete"),
        .voidDeck: .init(zone: .voidDeck, x: 1420, y: 70, indoor: true, surface: "concrete"),
        .liftL1: .init(zone: .liftL1, x: 1900, y: 70, indoor: true, surface: "tile"),
        .liftL7: .init(zone: .liftL7, x: 2200, y: 560, indoor: true, surface: "tile"),
        .corridor: .init(zone: .corridor, x: 2530, y: 560, indoor: true, surface: "tile"),
        .kitchen: .init(zone: .kitchen, x: 2960, y: 560, indoor: true, surface: "tile"),
        .livingRoom: .init(zone: .livingRoom, x: 3360, y: 560, indoor: true, surface: "wood"),
        .bedroom: .init(zone: .bedroom, x: 3780, y: 560, indoor: true, surface: "tile"),
        .kopitiam: .init(zone: .kopitiam, x: 4820, y: 70, indoor: false, surface: "tile")
    ]

    static let portals: [Portal] = [
        .init(from: .busStop, to: .walkway, isLift: false), .init(from: .walkway, to: .voidDeck, isLift: false),
        .init(from: .voidDeck, to: .liftL1, isLift: false), .init(from: .liftL1, to: .liftL7, isLift: true),
        .init(from: .liftL7, to: .corridor, isLift: false), .init(from: .corridor, to: .kitchen, isLift: false),
        .init(from: .kitchen, to: .livingRoom, isLift: false), .init(from: .livingRoom, to: .bedroom, isLift: false),
        .init(from: .voidDeck, to: .kopitiam, isLift: false), .init(from: .kopitiam, to: .voidDeck, isLift: false)
    ]
}

enum Pathfinder {
    static func route(from start: ZoneID, to goal: ZoneID) -> [ZoneID] {
        if start == goal { return [start] }
        var queue: [[ZoneID]] = [[start]]
        var visited: Set<ZoneID> = [start]
        while !queue.isEmpty {
            let path = queue.removeFirst()
            guard let last = path.last else { continue }
            let neighbours = WorldMap.portals.flatMap { portal -> [ZoneID] in
                if portal.from == last { return [portal.to] }
                if portal.to == last { return [portal.from] }
                return []
            }
            for next in neighbours {
                if next == goal { return path + [goal] }
                if visited.insert(next).inserted { queue.append(path + [next]) }
            }
        }
        return []
    }
}

struct WorldInteractable: Identifiable, Sendable {
    let id: String
    let zone: ZoneID
    let label: LText
    let kind: String
}

enum Interactables {
    static let all: [WorldInteractable] = [
        .init(id: "bowl", zone: .kitchen, label: LText("Steaming bowl"), kind: "Clue"),
        .init(id: "ahma", zone: .kitchen, label: LText("Ah Ma"), kind: "Neighbour"),
        .init(id: "bedroomDoor", zone: .bedroom, label: LText("Bedroom"), kind: "Room"),
        .init(id: "chess", zone: .voidDeck, label: LText("Chess table"), kind: "Neighbour"),
        .init(id: "aunties", zone: .walkway, label: LText("Morning aunties"), kind: "Neighbour"),
        .init(id: "stall", zone: .kopitiam, label: LText("Ah Huat's kopi stall"), kind: "Destination"),
        .init(id: "lift", zone: .liftL1, label: LText("Lift to L7"), kind: "Portal")
    ]
}
