import AVFoundation
import SwiftUI

struct TalkBoardView: View {
    @ObservedObject var state: GameState
    let realLife: Bool
    @State private var helperSide = true
    @State private var selectedIDs: [String] = []
    @State private var selectedAhMaIDs: [String] = []
    @State private var lastCaption: String?
    @State private var selectedCategory = TalkBoardCategory.all
    @State private var searchQuery = ""
    private let synthesizer = AVSpeechSynthesizer()

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x3) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Talk Board").font(JBType.display)
                    Text(realLife ? "Two-way helper and family cards" : "Siti's phone")
                        .font(JBType.subheadline)
                }
                Spacer()
                if realLife {
                    ShareLink(item: printablePhraseList) {
                        Label("Share / Print", systemImage: "square.and.arrow.up")
                    }
                    Button(helperSide ? "Flip to Ah Ma" : "Flip to Helper") {
                        helperSide.toggle()
                        selectedIDs.removeAll()
                        selectedAhMaIDs.removeAll()
                    }
                        .buttonStyle(JBButtonStyle(variant: .primary))
                        .accessibilityHint("Switches the large pictogram board")
                }
            }
            Text(UIStrings.privateDevice.text(state.language)).font(JBType.captionEmphasis)
            if !helperSide && realLife { ahMaSide } else { helperSideView }
            if !selectedIDs.isEmpty {
                HStack {
                    Text("Selected: \(selectedIDs.compactMap { Responses.byID[$0]?.meaning.text(state.language) }.joined(separator: ", "))")
                        .font(JBType.caption).lineLimit(2)
                    Spacer()
                    Button("Clear") { selectedIDs.removeAll() }
                    Button("Play") { playSelected() }.buttonStyle(JBButtonStyle(variant: .primary))
                    Button("Slow") { playSelected(rate: 0.75) }
                        .accessibilityLabel("Repeat selected phrases slowly")
                }
            }
            if realLife, !helperSide, !selectedAhMaIDs.isEmpty {
                HStack {
                    Text("Selected: \(selectedAhMaIDs.map { Words.byID[$0]?.gloss.text(state.language) ?? $0 }.joined(separator: ", "))")
                        .font(JBType.caption).lineLimit(2)
                    Spacer()
                    Button("Clear") { selectedAhMaIDs.removeAll() }
                    Button("Repeat") { playSelectedAhMa() }
                    Button("Slow") { playSelectedAhMa(rate: 0.75) }
                }
            }
            if let lastCaption, state.save.settings.alwaysCaptions || lastCaption.hasPrefix("Babble placeholder") {
                Text(lastCaption).font(JBType.caption).accessibilityLabel("Voice caption: \(lastCaption)")
            }
            if realLife {
                Text("The optional Share / Print sheet contains phrase text only and opens only when you choose it.")
                    .font(JBType.micro)
                    .foregroundStyle(JBColor.ink.opacity(0.72))
            }
        }
        .padding(Space.x4)
        .foregroundStyle(JBColor.ink)
        .background(JBColor.surface.ignoresSafeArea())
        .searchable(text: $searchQuery, prompt: "Search Talk Board phrases")
    }

    private var helperSideView: some View {
        VStack(spacing: Space.x2) {
            if state.language != .en && Responses.all.contains(where: { !$0.meaning.hasTranslation(for: state.language) }) {
                Label("English meanings are shown. Reviewed \(state.language.displayName) response translations are not included yet.", systemImage: "text.bubble")
                    .font(JBType.caption)
                    .foregroundStyle(JBColor.accentRust)
            }
            ScrollView(.horizontal) {
                HStack {
                    ForEach(TalkBoardCategory.allCases, id: \.self) { category in
                        Button(category.title) { selectedCategory = category }
                            .buttonStyle(JBButtonStyle(variant: .secondary))
                            .tint(selectedCategory == category ? JBColor.accent : JBColor.teal)
                            .accessibilityLabel(selectedCategory == category ? "\(category.title), selected" : category.title)
                    }
                }
            }
            .scrollIndicators(.hidden)
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: realLife ? 150 : 130), spacing: Space.x3)], spacing: Space.x3) {
                    ForEach(Array(filteredResponses.enumerated()), id: \.element.id) { index, response in
                        let isFavorite = state.save.favoriteResponseIDs.contains(response.id)
                        ZStack(alignment: .topTrailing) {
                            Button {
                                if selectedIDs.count < 3 { selectedIDs.append(response.id) }
                                if !realLife { state.playResponse(response.id) }
                            } label: {
                                VStack(spacing: Space.x2) {
                                    Image(systemName: response.concepts.first?.symbolName ?? "text.bubble").font(JBType.display)
                                    Text(response.meaning.text(state.language)).font(JBType.headline).multilineTextAlignment(.center)
                                    Text(roman(response.id)).font(JBType.caption).multilineTextAlignment(.center)
                                    if let audioID = response.audioID,
                                       case .recording = VoiceBank.resolve(audioID, caption: response.meaning.text(state.language)) {
                                        Label(VoiceBank.familySpeaker(for: audioID) ?? "Family voice", systemImage: "waveform").font(JBType.micro)
                                    } else {
                                        Text("Babble · captioned").font(JBType.micro)
                                    }
                                }
                                .frame(maxWidth: .infinity, minHeight: realLife ? 125 : 98)
                                .padding(Space.x3)
                                .background(isFavorite ? JBColor.surfaceButter : JBColor.surfaceRaised, in: RoundedRectangle(cornerRadius: Radius.lg))
                                .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(JBColor.ink, lineWidth: 2))
                            }
                            .buttonStyle(JBButtonStyle(variant: .ghost))
                            .accessibilityLabel("\(response.meaning.text(state.language)). \(roman(response.id)). Tap to play.")
                            .accessibilityHint("Family recording if installed, otherwise a labelled babble placeholder")
                            Button { toggleFavorite(response.id) } label: {
                                Image(systemName: isFavorite ? "star.fill" : "star")
                                    .font(JBType.title)
                                    .padding(Space.x2)
                                    .background(.regularMaterial, in: Circle())
                            }
                            .accessibilityLabel(isFavorite ? "Remove \(response.meaning.text(state.language)) from favourites" : "Add \(response.meaning.text(state.language)) to favourites")
                        }
                        .contextMenu {
                            Button(isFavorite ? "Remove favourite" : "Add favourite", systemImage: "star") {
                                toggleFavorite(response.id)
                            }
                        }
                        .accessibilityElement(children: .contain)
                        .jbStaggered(index: index)
                    }
                }
            }
        }
    }

    private var ahMaSide: some View {
        ScrollView {
            VStack(spacing: Space.x3) {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(TalkBoardCategory.allCases, id: \.self) { category in
                            Button(category.title) { selectedCategory = category }
                                .buttonStyle(JBButtonStyle(variant: .secondary))
                                .tint(selectedCategory == category ? JBColor.accent : JBColor.teal)
                        }
                    }
                }
                .scrollIndicators(.hidden)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: Space.x3)], spacing: Space.x3) {
                    ForEach(Array(filteredAhMaWords.enumerated()), id: \.element.id) { index, word in
                        let concept = word.concept
                        let isFavorite = state.save.favoriteConcepts.contains(concept)
                        ZStack(alignment: .topTrailing) {
                            Button {
                                let phrase = word.gloss.text(state.language)
                                selectedAhMaIDs = [word.id]
                                lastCaption = "Helper phrase: \(phrase). \(state.language == .en ? "English gloss." : "Translation is unverified.")"
                                if word.gloss.hasTranslation(for: state.language) { speakHelperPhrase(phrase, wordID: word.id) }
                            } label: {
                                VStack(spacing: Space.x2) {
                                    Image(systemName: concept.symbolName).font(JBType.hanzi)
                                    Text(word.gloss.text(state.language)).font(JBType.headline)
                                    if state.save.settings.showHanzi, let hanzi = word.hanzi { Text(hanzi).font(JBType.headline) }
                                    Text(word.gloss.hasTranslation(for: state.language)
                                        ? (state.language == .en ? "English" : "Draft translation")
                                        : "English gloss · no \(state.language.displayName) text")
                                        .font(JBType.micro)
                                }
                                .frame(maxWidth: .infinity, minHeight: 126)
                                .padding(Space.x3)
                                .background(isFavorite ? JBColor.surfaceButter : JBColor.surfaceRaised, in: RoundedRectangle(cornerRadius: Radius.lg))
                                .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(JBColor.ink, lineWidth: 2))
                            }
                            .buttonStyle(JBButtonStyle(variant: .ghost))
                            .accessibilityLabel("\(word.gloss.text(state.language)), draft translation")
                            Button { toggleFavorite(concept) } label: {
                                Image(systemName: isFavorite ? "star.fill" : "star")
                                    .font(JBType.title)
                                    .padding(Space.x2)
                                    .background(.regularMaterial, in: Circle())
                            }
                            .accessibilityLabel(isFavorite ? "Remove \(word.gloss.text(state.language)) from favourites" : "Add \(word.gloss.text(state.language)) to favourites")
                        }
                        .jbStaggered(index: index)
                    }
                }
            }
        }
    }

    private var ahMaConcepts: [ConceptID] {
        [.pain, .leg, .head, .stomach, .toilet, .eat, .drink, .water, .sleep, .cold, .hot, .scared, .lonely, .happy, .goHome, .thanks]
    }

    private var filteredAhMaWords: [Word] {
        ahMaConcepts.filter { concept in
            if selectedCategory == .favorites && !state.save.favoriteConcepts.contains(concept) { return false }
            return selectedCategory.matches(concept)
        }
        .compactMap { concept in Words.all.first(where: { $0.concept == concept }) }
    }

    private var filteredResponses: [Response] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        return Responses.all.filter { response in
            if selectedCategory == .favorites && !state.save.favoriteResponseIDs.contains(response.id) { return false }
            if !selectedCategory.matches(response) { return false }
            if query.isEmpty { return true }
            return response.meaning.text(state.language).localizedCaseInsensitiveContains(query)
                || roman(response.id).localizedCaseInsensitiveContains(query)
        }
    }

    private func toggleFavorite(_ id: String) {
        if state.save.favoriteResponseIDs.contains(id) { state.save.favoriteResponseIDs.remove(id) }
        else { state.save.favoriteResponseIDs.insert(id) }
    }

    private func toggleFavorite(_ concept: ConceptID) {
        if state.save.favoriteConcepts.contains(concept) { state.save.favoriteConcepts.remove(concept) }
        else { state.save.favoriteConcepts.insert(concept) }
    }

    private func playSelected(rate: Float = 1) {
        let ids = selectedIDs
        Task { @MainActor in
            for id in ids {
                if realLife { playFamily(id, rate: rate) }
                else { state.playResponse(id, rate: rate) }
                try? await Task.sleep(for: .seconds(lineDuration(id, rate: rate) + 0.12))
            }
        }
    }

    private func lineDuration(_ id: String, rate: Float) -> Double {
        guard let response = Responses.byID[id] else { return 1 }
        let caption = response.meaning.text(state.language)
        switch VoiceBank.resolve(response.audioID ?? id, caption: caption) {
        case let .recording(url):
            guard let player = try? AVAudioPlayer(contentsOf: url) else { return 1 }
            return Double(player.duration) / Double(max(rate, 0.25))
        case let .babble(data, _):
            guard let player = try? AVAudioPlayer(data: data) else { return 1 }
            return Double(player.duration) / Double(max(rate, 0.25))
        }
    }

    private func playFamily(_ id: String, rate: Float) {
        guard let response = Responses.byID[id] else { return }
        let caption = "\(response.meaning.text(state.language)). \(roman(id))"
        if case let .babble(_, fallbackCaption) = VoiceBank.resolve(response.audioID ?? id, caption: caption) {
            lastCaption = fallbackCaption
        } else {
            lastCaption = state.save.settings.alwaysCaptions ? caption : nil
        }
        AudioDirector.shared.playFamilyLine(response.audioID ?? id, caption: caption, rate: rate)
    }

    private func playSelectedAhMa(rate: Float = 1) {
        for id in selectedAhMaIDs {
            guard let word = Words.byID[id] else { continue }
            speakHelperPhrase(word.gloss.text(state.language), wordID: id, rate: rate)
        }
    }

    private func speakHelperPhrase(_ text: String, wordID: String, rate: Float = 1) {
        if let url = VoiceBank.helperRecordingURL(for: wordID) {
            lastCaption = text
            AudioDirector.shared.play(url, rate: rate)
            return
        }
        let languageCode: String
        switch state.language { case .en: languageCode = "en-SG"; case .id: languageCode = "id-ID"; case .fil: languageCode = "fil-PH"; case .my: languageCode = "my-MM" }
        guard let voice = AVSpeechSynthesisVoice(language: languageCode) else {
            lastCaption = "No installed speech voice. Showing the phrase with its icon."
            return
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * rate
        synthesizer.speak(utterance)
    }

    private func roman(_ id: String) -> String {
        let exact: [String: String] = [
            "r01": "Wa buay jiak.", "r02": "Kha tia?", "r03": "Wa ti chia.", "r04": "Lim zui.",
            "r05": "Jiak ioh.", "r06": "Ai pang jio bo?", "r07": "Ai khun bo?", "r08": "Kuann bo?",
            "r09": "M-bian kiann.", "r10": "Ah Ma, lu e tiam ho jiak bo?", "r11": "Lai, lim kopi.",
            "r12": "Lu e tiam bo liao.", "r13": "Ho jiak!", "r14": "Kam siah.", "r15": "Jiak ba buay?", "r16": "Wa jiak ba liao."
        ]
        return exact[id] ?? id
    }

    private var printablePhraseList: String {
        let rows = Responses.all.map { response in
            "\(roman(response.id)) — \(response.meaning.en)"
        }
        return (["Jiak Ba? · Talk Board phrases · Hokkien drafts, unverified"] + rows).joined(separator: "\n")
    }
}

private enum TalkBoardCategory: String, CaseIterable, Hashable {
    case all, favorites, body, needs, feelings, food, people, places

    var title: String {
        switch self {
        case .all: "All"
        case .favorites: "Favourites"
        case .body: "Body"
        case .needs: "Needs"
        case .feelings: "Feelings"
        case .food: "Food"
        case .people: "People"
        case .places: "Places"
        }
    }

    func matches(_ response: Response) -> Bool {
        let concepts: Set<ConceptID>
        switch self {
        case .all, .favorites: return true
        case .body: concepts = [.pain, .leg, .head, .stomach]
        case .needs: concepts = [.drink, .water, .sleep, .toilet, .medicine, .cold, .hot, .goHome]
        case .feelings: concepts = [.thanks, .goodKind, .good, .scared, .lonely, .happy]
        case .food: concepts = [.eat, .full, .coffee, .black, .noSugar, .iced, .tasty]
        case .people: concepts = [.come, .me, .you, .here, .people, .home, .shop, .whereQ]
        case .places: concepts = [.home, .shop, .whereQ, .goHome]
        }
        return response.concepts.contains(where: concepts.contains)
    }

    func matches(_ concept: ConceptID) -> Bool {
        let response = Response(id: "", tokens: [], meaning: LText(""), audioID: nil, concepts: [concept], verified: false)
        return matches(response)
    }
}
