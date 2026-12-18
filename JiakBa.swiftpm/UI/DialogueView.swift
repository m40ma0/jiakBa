import SwiftUI

struct DialogueView: View {
    @ObservedObject var state: GameState
    let utterance: Utterance
    @State private var playbackCaption: String?
    @State private var playbackRequiresCaption = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(speakerName(utterance.speaker))
                    .font(.headline)
                Spacer()
                Button {
                    replay()
                } label: { Label("Replay", systemImage: "repeat") }
                    .labelStyle(.iconOnly)
                    .accessibilityLabel("Replay \(speakerName(utterance.speaker))")
                Button {
                    replay(rate: 0.75)
                } label: { Label("Slow", systemImage: "tortoise") }
                    .accessibilityLabel("Replay slowly")
                Button {
                    playbackCaption = utterance.translation.text(state.language)
                    if state.save.settings.readAloud,
                       !SpeechDirector.shared.speak(playbackCaption!, language: state.language) {
                        playbackCaption = "No installed read-aloud voice. Caption: \(utterance.translation.text(state.language))"
                    }
                } label: { Label("Read translation", systemImage: "text.quote") }
            }
            FlowTokens(state: state, tokens: utterance.tokens)
            if utterance.tokens.allSatisfy({ token in
                if case let .word(id) = token { return isKnown(id) }
                return true
            }) {
                Text(utterance.translation.text(state.language))
                    .font(.subheadline.weight(.semibold))
                    .accessibilityLabel("Translation: \(utterance.translation.text(state.language))")
            }
            if let playbackCaption, state.save.settings.alwaysCaptions || playbackRequiresCaption {
                Text(playbackCaption)
                    .font(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.75))
                    .accessibilityLabel("Caption: \(playbackCaption)")
            }
        }
        .padding(12)
        .foregroundStyle(Palette.ink)
        .background(Palette.paper.opacity(0.88), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .contain)
    }

    private func replay(rate: Float = 1) {
        let text = utterance.translation.text(state.language)
        let lineID = utterance.audioID ?? utterance.id
        if utterance.id == "u_p04" { state.soundCue = "Ah Ma calling from the bedroom" }
        switch VoiceBank.resolve(lineID, caption: text) {
        case let .babble(_, caption):
            playbackCaption = caption
            playbackRequiresCaption = true
        case .recording:
            playbackCaption = text
            playbackRequiresCaption = false
        }
        AudioDirector.shared.playFamilyLine(lineID, caption: text, rate: rate)
    }

    private func isKnown(_ id: String) -> Bool {
        if Pages.all.contains(where: { $0.preRevealed.contains(id) }) { return true }
        if state.language == .id, Words.byID[id]?.sharedMalay != nil { return true }
        return (state.save.words[id]?.level ?? .unknown) != .unknown
    }

    private func speakerName(_ speaker: SpeakerID) -> String {
        switch speaker {
        case .ahma: "Ah Ma"
        case .siti: "Siti"
        case .jun: "Jun"
        case .uncleLim: "Uncle Lim"
        case .ahHuat: "Ah Huat"
        case .rajan: "Mr Rajan"
        case .kakWati: "Kak Wati"
        case .narrator: "Narrator"
        }
    }
}

private struct FlowTokens: View {
    @ObservedObject var state: GameState
    let tokens: [Token]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) { tokenViews }
            VStack(alignment: .leading, spacing: 6) { tokenViews }
        }
    }

    @ViewBuilder private var tokenViews: some View {
        ForEach(Array(tokens.enumerated()), id: \.offset) { _, token in
            switch token {
            case let .word(id):
                if let word = Words.byID[id] {
                    let known = Pages.all.contains(where: { $0.preRevealed.contains(id) })
                        || (state.save.words[id]?.level ?? .unknown) != .unknown
                        || (state.language == .id && word.sharedMalay != nil)
                    Button {
                        if let audioID = word.wordAudioID {
                            AudioDirector.shared.playFamilyLine(audioID, caption: word.gloss.text(state.language))
                        }
                    } label: {
                        VStack(spacing: 2) {
                            if known { Text(word.gloss.text(state.language)).font(.headline.bold()) }
                            Text(word.roman)
                                .font(known ? .caption : .body)
                                .blur(radius: known ? 0 : 1.5)
                            if state.save.settings.showPOJ, known, let poj = word.poj {
                                Text("POJ · \(poj)").font(.caption2)
                            }
                            if state.save.settings.showHanzi, let hanzi = word.hanzi { Text(hanzi).font(.caption2) }
                            if word.id == "w_makan", state.save.words[word.id]?.level == .mastered {
                                Text(UIStrings.sharedWord.text(state.language))
                                    .font(.caption2.bold())
                                    .foregroundStyle(Palette.teal)
                            }
                        }
                        .padding(6)
                        .foregroundStyle(Palette.ink)
                        .background(known ? Palette.mint : Palette.butter, in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(known ? "\(word.gloss.text(state.language)), \(word.roman)\(word.id == "w_makan" && state.save.words[word.id]?.level == .mastered ? ", shared word" : "")" : "Unknown word, spelled \(word.roman.map(String.init).joined(separator: "-")); double-tap to hear")
                    .accessibilityHint("Plays the recorded Hokkien word")
                }
            case let .particle(text), let .text(text):
                Text(text).font(.headline).accessibilityLabel(text)
            }
        }
    }
}
