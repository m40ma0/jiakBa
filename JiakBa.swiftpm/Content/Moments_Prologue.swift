import Foundation

struct PrologueBeat: Identifiable, Sendable {
    let id: String
    let title: LText
    let caption: LText
    let zone: ZoneID
    let utteranceID: String?
}

enum Prologue {
    static let beats: [PrologueBeat] = [
        .init(id: "title", title: LText("Jiak Ba?"), caption: LText("食飽未？ · Have you eaten?"), zone: .busStop, utteranceID: nil),
        .init(id: "arrival", title: LText("Arrival"), caption: LText("Siti, 27, from Central Java. First day in Singapore. Tap anywhere to walk."), zone: .busStop, utteranceID: "u_p01"),
        .init(id: "lift", title: LText("Up to the seventh floor"), caption: LText("A lift ride past a dozen neighbours and their small evening moments."), zone: .liftL1, utteranceID: nil),
        .init(id: "meeting", title: LText("A new home"), caption: LText("Jun opens the gate. Ah Ma is waiting at the table."), zone: .corridor, utteranceID: nil),
        .init(id: "greeting", title: LText("Have you eaten?"), caption: LText("Look for clues in Ah Ma's words."), zone: .kitchen, utteranceID: "u_p02"),
        .init(id: "night", title: LText("A call in the night"), caption: LText("Ah Ma calls softly from the bedroom. Listen to the bundled clip when a model is available."), zone: .bedroom, utteranceID: "u_p04"),
        .init(id: "speakingBack", title: LText("I'm here"), caption: LText("Choose a kind response. You can understand care before you know every word."), zone: .bedroom, utteranceID: "u_p05"),
        .init(id: "memory", title: LText("Ah Ma's stall"), caption: LText("A memory of the 1960s stall opens with the first light of dawn."), zone: .livingRoom, utteranceID: "u_p06"),
        .init(id: "endCard", title: LText("Jiak Ba?"), caption: LText("A world to learn in, and a Talk Board for real life, in your family's voices."), zone: .livingRoom, utteranceID: nil)
    ]
}
