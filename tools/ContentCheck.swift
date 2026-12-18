import Foundation
import Darwin

@main
struct ContentCheck {
    static func main() {
        var errors: [String] = []
        let wordIDs = Words.all.map(\.id)
        if Set(wordIDs).count != wordIDs.count { errors.append("duplicate word ID") }
        if Set(Pages.all.map(\.id)).count != Pages.all.count { errors.append("duplicate journal page ID") }
        if Set(Utterances.all.map(\.id)).count != Utterances.all.count { errors.append("duplicate utterance ID") }
        if Set(Responses.all.map(\.id)).count != Responses.all.count { errors.append("duplicate response ID") }
        if Set(Clues.all.map(\.id)).count != Clues.all.count { errors.append("duplicate clue ID") }
        if Set(EnglishLines.all.map(\.id)).count != EnglishLines.all.count { errors.append("duplicate English line ID") }
        if Set(NeighbourStories.all.map(\.id)).count != NeighbourStories.all.count { errors.append("duplicate neighbour story ID") }

        for page in Pages.all {
            for id in page.wordIDs + page.preRevealed where Words.byID[id] == nil {
                errors.append("\(page.id) references missing word \(id)")
            }
        }
        for utterance in Utterances.all {
            for token in utterance.tokens {
                if case let .word(id) = token, Words.byID[id] == nil { errors.append("\(utterance.id) references missing word \(id)") }
            }
        }
        for response in Responses.all {
            if response.verified { errors.append("\(response.id) is marked verified without a human language review") }
            for token in response.tokens {
                if case let .word(id) = token, Words.byID[id] == nil { errors.append("\(response.id) references missing word \(id)") }
            }
        }
        for story in NeighbourStories.all where story.neighbourID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Neighbour story \(story.id) has no neighbour ID")
        }
        for beat in Prologue.beats {
            if let utteranceID = beat.utteranceID, Utterances.byID[utteranceID] == nil {
                errors.append("Prologue beat \(beat.id) references missing utterance \(utteranceID)")
            }
        }
        for beat in ChapterOne.beats {
            if let utteranceID = beat.utteranceID, Utterances.byID[utteranceID] == nil {
                errors.append("Chapter 1 beat \(beat.id) references missing utterance \(utteranceID)")
            }
        }
        for id in DailyBreakfast.utteranceIDs where Utterances.byID[id] == nil {
            errors.append("Daily Breakfast references missing utterance \(id)")
        }
        for utterance in Utterances.all where utterance.verified {
            errors.append("\(utterance.id) is marked verified without a human language review")
        }
        for text in allTexts where text.en.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("an LText has no English value")
        }
        for text in allTexts where text.verified != [.en] {
            errors.append("non-English LText was marked verified without native-speaker review")
        }
        for word in Words.all where word.verified {
            errors.append("\(word.id) is marked verified; only a human native speaker may do that")
        }
        for text in allTexts where text.id != nil && text.verified.contains(.id) == false {
            print("Unverified Indonesian: \(text.id!)")
        }
        for text in allTexts where text.fil != nil && text.verified.contains(.fil) == false {
            print("Unverified Filipino: \(text.fil!)")
        }
        for text in allTexts where text.my != nil && text.verified.contains(.my) == false {
            print("Unverified Burmese: \(text.my!)")
        }
        for word in Words.all where !word.verified { print("Unverified Hokkien: \(word.id) · \(word.roman)") }

        let voiceFolder = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("JiakBa.swiftpm/Resources/Voices", isDirectory: true)
        let requiredAudio = ["uncleLim_u_p01", "ahma_u_p02", "ahma_u_p03", "ahma_u_p04", "ahma_u_p05", "ahma_u_p06", "jun_j01", "fam_r01", "fam_r02", "fam_r03"]
        let files = (try? FileManager.default.contentsOfDirectory(atPath: voiceFolder.path)) ?? []
        let missingAudio = requiredAudio.filter { expected in !files.contains(where: { $0 == "\(expected).m4a" }) }
        if !missingAudio.isEmpty {
            print("Missing required Prologue audio: \(missingAudio.joined(separator: ", "))")
            errors.append("required Prologue audio is missing")
        }

        writeTranslationReview()
        print("Words: \(Words.all.count), pages: \(Pages.all.count), utterances: \(Utterances.all.count), responses: \(Responses.all.count)")
        if errors.isEmpty {
            print("ContentCheck: green")
        } else {
            for error in errors { fputs("ERROR: \(error)\n", stderr) }
            fputs("ContentCheck: \(errors.count) issue(s)\n", stderr)
            exit(1)
        }
    }

    private static var allTexts: [LText] {
        Words.all.map(\.gloss) + Pages.all.map(\.title) + Utterances.all.map(\.translation)
            + Responses.all.map(\.meaning) + Clues.all.map(\.label) + CareTips.all + UIStrings.all
            + Prologue.beats.flatMap { [$0.title, $0.caption] }
            + ChapterOne.beats.flatMap { [$0.title, $0.caption] } + DailyBreakfast.challenges
            + EnglishLines.all.map(\.text) + NeighbourStories.all.flatMap { [$0.title, $0.text] }
    }

    private static func writeTranslationReview() {
        var lines = ["# Translation Review", "", "Generated by `tools/content_check.sh`. Only mark a language verified after a native speaker checks it.", "", "| ID | English | Indonesian draft | Filipino draft | Burmese draft |", "|---|---|---|---|---|"]
        for (index, text) in allTexts.enumerated() {
            lines.append("| text_\(index + 1) | \(escape(text.en)) | \(escape(text.id ?? "")) | \(escape(text.fil ?? "")) | \(escape(text.my ?? "")) |")
        }
        for word in Words.all {
            lines.append("| \(word.id) | \(escape(word.gloss.en)) | \(escape(word.gloss.id ?? "")) | \(escape(word.gloss.fil ?? "")) |  |")
        }
        let url = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("docs/TRANSLATION_REVIEW.md")
        try? lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
    }

    private static func escape(_ value: String) -> String { value.replacingOccurrences(of: "|", with: "\\|") }
}
