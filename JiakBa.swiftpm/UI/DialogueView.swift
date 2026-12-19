import SwiftUI

struct DialogueView: View {
    @ObservedObject var state: GameState
    let utterance: Utterance
    var autoplay = false
    var autoplayDelay: TimeInterval = 0
    var onAutoAdvance: (() -> Void)? = nil
    var scene: WorldScene? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var playbackCaption: String?
    @State private var playbackRequiresCaption = false
    @State private var playbackGeneration = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x2) {
            HStack {
                Text(speakerName(utterance.speaker))
                    .font(JBType.headline)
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
                    state.notePrologueInteraction()
                    playbackCaption = utterance.translation.text(state.language)
                    if state.save.settings.readAloud,
                       !SpeechDirector.shared.speak(playbackCaption!, language: state.language) {
                        playbackCaption = "No installed read-aloud voice. Caption: \(utterance.translation.text(state.language))"
                    }
                } label: { Label("Read translation", systemImage: "text.quote") }
            }
            FlowTokens(state: state, tokens: utterance.tokens)
            if allTokensKnown {
                Text(utterance.translation.text(state.language))
                    .font(JBType.subheadlineEmphasis)
                    .accessibilityLabel("Translation: \(utterance.translation.text(state.language))")
                    .transition(Motion.overlayTransition(reduceMotion: reduceMotion, edge: .bottom))
            }
            if let playbackCaption, state.save.settings.alwaysCaptions || playbackRequiresCaption {
                Text(playbackCaption)
                    .font(JBType.caption)
                    .foregroundStyle(JBColor.ink.opacity(0.75))
                    .accessibilityLabel("Caption: \(playbackCaption)")
            }
        }
        .buttonStyle(JBButtonStyle(variant: .ghost))
        .padding(Space.x3)
        .foregroundStyle(JBColor.ink)
        .background(JBColor.surface.opacity(0.88), in: RoundedRectangle(cornerRadius: Radius.lg))
        .animation(Motion.gentle(reduceMotion: reduceMotion), value: allTokensKnown)
        .accessibilityElement(children: .contain)
        .task(id: utterance.id) {
            guard autoplay else { return }
            let generation = playbackGeneration
            let interactionRevision = state.prologueInteractionRevision
            if autoplayDelay > 0 {
                try? await Task.sleep(for: .seconds(autoplayDelay))
                guard !Task.isCancelled,
                      generation == playbackGeneration,
                      interactionRevision == state.prologueInteractionRevision else { return }
            }
            replay(automatic: true)
            let lineID = utterance.audioID ?? utterance.id
            let caption = utterance.translation.text(state.language)
            let duration = AudioDirector.shared.duration(for: lineID, caption: caption)
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled, generation == playbackGeneration else { return }
            scene?.endDialogueFocus()
            guard let onAutoAdvance else { return }
            try? await Task.sleep(for: .seconds(1.2))
            guard !Task.isCancelled,
                  generation == playbackGeneration,
                  interactionRevision == state.prologueInteractionRevision else { return }
            onAutoAdvance()
        }
    }

    private var allTokensKnown: Bool {
        utterance.tokens.allSatisfy { token in
            if case let .word(id) = token { return isKnown(id) }
            return true
        }
    }

    private func replay(rate: Float = 1, automatic: Bool = false) {
        if !automatic {
            playbackGeneration += 1
            state.notePrologueInteraction()
        }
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
        scene?.beginDialogueFocus()
        AudioDirector.shared.playFamilyLine(lineID, caption: text, rate: rate)
        guard !automatic else { return }
        let generation = playbackGeneration
        let duration = AudioDirector.shared.duration(for: lineID, caption: text, rate: rate)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled, generation == playbackGeneration else { return }
            scene?.endDialogueFocus()
        }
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
            HStack(spacing: Space.x2) { tokenViews }
            VStack(alignment: .leading, spacing: Space.x2) { tokenViews }
        }
    }

    @ViewBuilder private var tokenViews: some View {
        ForEach(Array(tokens.enumerated()), id: \.offset) { index, token in
            switch token {
            case let .word(id):
                if let word = Words.byID[id] {
                    let known = Pages.all.contains(where: { $0.preRevealed.contains(id) })
                        || (state.save.words[id]?.level ?? .unknown) != .unknown
                        || (state.language == .id && word.sharedMalay != nil)
                    let detailParts = [
                        state.save.settings.showPOJ && known ? word.poj.map { "POJ · \($0)" } : nil,
                        state.save.settings.showHanzi ? word.hanzi : nil
                    ].compactMap { $0 }
                    let mastered = word.id == "w_makan" && state.save.words[word.id]?.level == .mastered
                    JBTokenView(
                        kind: known ? .known : .unknown,
                        roman: word.roman,
                        meaning: known ? word.gloss.text(state.language) : nil,
                        detail: detailParts.isEmpty ? nil : detailParts.joined(separator: " · "),
                        badge: mastered ? UIStrings.sharedWord.text(state.language) : nil,
                        revealIndex: index,
                        action: {
                            state.notePrologueInteraction()
                            if let audioID = word.wordAudioID { AudioDirector.shared.playFamilyLine(audioID, caption: word.gloss.text(state.language)) }
                        },
                        accessibilityLabel: known ? "\(word.gloss.text(state.language)), \(word.roman)\(mastered ? ", shared word" : "")" : "Unknown word, spelled \(word.roman.map(String.init).joined(separator: "-")); double-tap to hear",
                        accessibilityHint: "Plays the recorded Hokkien word"
                    )
                }
            case let .particle(text), let .text(text):
                JBTokenView(kind: .particle, roman: text, revealIndex: index, accessibilityLabel: text)
            }
        }
    }
}
