import Foundation

enum UIStrings {
    static let begin = LText("Begin", id: "Mulai", fil: "Simulan")
    static let realLife = LText("Real Life Mode", id: "Mode Kehidupan Nyata", fil: "Tunay na Buhay")
    static let continueText = LText("Continue", id: "Lanjutkan", fil: "Magpatuloy")
    static let seal = LText("Seal page", id: "Segel halaman", fil: "Selyuhan ang pahina")
    static let notQuite = LText("Not quite… listen again.", id: "Belum tepat… dengarkan lagi.", fil: "Hindi pa… pakinggan muli.")
    static let sharedWord = LText("Shared word!", id: "Kata bersama!", fil: "Magkaparehong salita!")
    static let listen = LText("Listen", id: "Dengarkan", fil: "Makinig")
    static let confirm = LText("Confirm", id: "Konfirmasi", fil: "Kumpirmahin")
    static let notSure = LText("Not sure. Is it one of these?", id: "Belum yakin. Salah satu dari ini?", fil: "Hindi tiyak. Isa ba rito?")
    static let privateDevice = LText("Nothing leaves this device.", id: "Semua tetap di perangkat ini.", fil: "Nananatili ito sa device na ito.")
    static let moreLanguagesDraft = LText("More languages (draft)")
    static let modelMissing = LText("Listening model not installed yet")
    static let noRecording = LText("No family recording is installed. This is a labelled babble placeholder, not Hokkien.")
    static let j01 = LText("You must be Siti! Ah Ma's inside. She only speaks Hokkien… I'm not much better, sorry.")
    static let j02 = LText("I recorded my voice for your Talk Board last night. My Hokkien's terrible, but Ah Ma laughed, so… good sign?")
    static let n01 = LText("You don't know these words yet. You understand them anyway.")

    static let all: [LText] = [begin, realLife, continueText, seal, notQuite, sharedWord, listen, confirm, notSure, privateDevice, moreLanguagesDraft, modelMissing, noRecording, j01, j02, n01]

    static func text(_ text: LText, in language: Lang) -> String { text.text(language) }
}
