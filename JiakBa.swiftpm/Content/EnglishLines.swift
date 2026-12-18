import Foundation

struct EnglishLine: Identifiable, Sendable {
    let id: String
    let speaker: SpeakerID
    let text: LText
    let audioID: String?
}

enum EnglishLines {
    static let all: [EnglishLine] = [
        .init(id: "j01", speaker: .jun, text: LText("You must be Siti! Ah Ma's inside. She only speaks Hokkien… I'm not much better, sorry."), audioID: "jun_j01"),
        .init(id: "j02", speaker: .jun, text: LText("I recorded my voice for your Talk Board last night. My Hokkien's terrible, but Ah Ma laughed, so… good sign?"), audioID: "jun_j02"),
        .init(id: "k01", speaker: .kakWati, text: LText("When she's confused, arguing makes her feel alone. Ask about the memory, or gently change the activity. It helps."), audioID: "kakWati_k01"),
        .init(id: "n01", speaker: .narrator, text: LText("You don't know these words yet. You understand them anyway."), audioID: nil)
    ]
    static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
}
