import Foundation

struct PrologueBeat: Identifiable, Sendable {
    let id: String
    let time: String
    let title: LText
    let caption: LText
    let zone: ZoneID
    let utteranceID: String?
}

enum Prologue {
    static let beats: [PrologueBeat] = [
        .init(id: "title", time: "0:00–0:08", title: LText("Jiak Ba?"), caption: LText("食飽未？ · Have you eaten?"), zone: .busStop, utteranceID: nil),
        .init(id: "arrival", time: "0:08–0:30", title: LText("Arrival"), caption: LText("Siti, 27, from Central Java. First day in Singapore. Tap anywhere to walk."), zone: .busStop, utteranceID: "u_p01"),
        .init(id: "lift", time: "0:30–0:42", title: LText("Up to the seventh floor"), caption: LText("A lift ride past a dozen neighbours and their small evening moments."), zone: .liftL1, utteranceID: nil),
        .init(id: "meeting", time: "0:42–0:55", title: LText("A new home"), caption: LText("Jun opens the gate. Ah Ma is waiting at the table."), zone: .corridor, utteranceID: nil),
        .init(id: "greeting", time: "0:55–1:35", title: LText("Have you eaten?"), caption: LText("Look for clues in Ah Ma's words. The bowl means eat; her gesture means full."), zone: .kitchen, utteranceID: "u_p02"),
        .init(id: "night", time: "1:35–2:15", title: LText("A call in the night"), caption: LText("Ah Ma calls softly from the bedroom. Listen to the bundled clip when a model is available."), zone: .bedroom, utteranceID: "u_p04"),
        .init(id: "speakingBack", time: "2:15–2:40", title: LText("I'm here"), caption: LText("Choose a kind response. You can understand care before you know every word."), zone: .bedroom, utteranceID: "u_p05"),
        .init(id: "memory", time: "2:40–3:00", title: LText("Ah Ma's stall"), caption: LText("A memory of the 1960s stall opens with the first light of dawn."), zone: .livingRoom, utteranceID: "u_p06"),
        .init(id: "endCard", time: "3:00", title: LText("Jiak Ba?"), caption: LText("A world to learn in, and a Talk Board for real life, in your family's voices."), zone: .livingRoom, utteranceID: nil)
    ]
}
