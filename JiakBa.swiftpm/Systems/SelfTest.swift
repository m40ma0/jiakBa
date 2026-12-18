import Foundation

struct SelfTestReport {
    let errors: [String]
    let warnings: [String]
    var isGreen: Bool { errors.isEmpty }
}

enum SelfTest {
    static func run() -> SelfTestReport {
        var errors: [String] = []
        var warnings: [String] = []
        func unique(_ ids: [String], kind: String) {
            if Set(ids).count != ids.count { errors.append("Duplicate \(kind) ID") }
        }
        unique(Words.all.map(\.id), kind: "word")
        unique(Pages.all.map(\.id), kind: "page")
        unique(Utterances.all.map(\.id), kind: "utterance")
        unique(Responses.all.map(\.id), kind: "response")
        unique(Clues.all.map(\.id), kind: "clue")
        unique(NeighbourStories.all.map(\.id), kind: "neighbour story")
        for page in Pages.all {
            for id in page.wordIDs + page.preRevealed where Words.byID[id] == nil { errors.append("Missing word \(id) in \(page.id)") }
        }
        for utterance in Utterances.all {
            for token in utterance.tokens {
                if case let .word(id) = token, Words.byID[id] == nil { errors.append("Missing token word \(id) in \(utterance.id)") }
            }
        }
        for response in Responses.all {
            for token in response.tokens {
                if case let .word(id) = token, Words.byID[id] == nil { errors.append("Missing token word \(id) in \(response.id)") }
            }
        }
        for beat in Prologue.beats {
            if let id = beat.utteranceID, Utterances.byID[id] == nil { errors.append("Missing story utterance \(id)") }
        }
        for beat in ChapterOne.beats {
            if let id = beat.utteranceID, Utterances.byID[id] == nil { errors.append("Missing story utterance \(id)") }
        }
        for id in DailyBreakfast.utteranceIDs where Utterances.byID[id] == nil { errors.append("Missing Daily Breakfast utterance \(id)") }
        for text in UIStrings.all + NeighbourStories.all.flatMap({ [$0.title, $0.text] }) where text.en.isEmpty {
            errors.append("An English UI or story string is empty")
        }
        if ResourceLocator.url("AhMaEar.mlmodelbin", subdirectory: "Models") == nil { warnings.append("Ear model not installed") }
        if ResourceLocator.url("ahma_u_p04.m4a", subdirectory: "Voices") == nil { warnings.append("Prologue audio not installed") }
        if Words.all.contains(where: { $0.verified }) { errors.append("Hokkien is marked verified without native-speaker review") }
        return SelfTestReport(errors: errors, warnings: warnings)
    }
}
