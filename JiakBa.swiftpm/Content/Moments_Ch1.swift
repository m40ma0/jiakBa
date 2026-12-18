import Foundation

struct ChapterBeat: Identifiable, Sendable {
    let id: String
    let title: LText
    let caption: LText
    let zone: ZoneID
    let utteranceID: String?
}

enum ChapterOne {
    static let beats: [ChapterBeat] = [
        .init(id: "order", title: LText("Ah Ma's usual"), caption: LText("Work out the kopi order from the clues and build it from the cards."), zone: .kopitiam, utteranceID: "u_c01"),
        .init(id: "chope", title: LText("Chope a table"), caption: LText("A tissue packet saves this table. This local custom is called chope."), zone: .kopitiam, utteranceID: "u_c02"),
        .init(id: "sharedWords", title: LText("A familiar bridge"), caption: LText("Rajan greets Ah Ma in bazaar Malay. Siti understands shared words."), zone: .kopitiam, utteranceID: "u_c04"),
        .init(id: "careChoice", title: LText("Where is my stall?"), caption: LText("Choose to validate the memory, gently redirect, or contradict. There is no fail state."), zone: .kopitiam, utteranceID: "u_c06"),
        .init(id: "memory", title: LText("Ah Ma's stall, 1968"), caption: LText("Ah Ma remembers the people who came to eat."), zone: .kopitiam, utteranceID: "u_c07"),
        .init(id: "ending", title: LText("Ho jiak!"), caption: LText("Ah Ma teaches Siti a phrase for delicious. Daily Breakfast is now open."), zone: .kopitiam, utteranceID: "u_c09")
    ]
}
