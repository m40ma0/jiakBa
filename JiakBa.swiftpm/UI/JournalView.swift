import SwiftUI

struct JournalView: View {
    @ObservedObject var state: GameState

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x2) {
            HStack {
                Text("Siti's Decipher Journal")
                    .font(JBType.display)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 12)
                Picker("Page", selection: $state.journalPageID) {
                    ForEach(Pages.all) { page in Text(page.title.text(state.language)).tag(page.id) }
                }
                .pickerStyle(.menu)
            }
            if let page = Pages.all.first(where: { $0.id == state.journalPageID }) {
                Text(page.title.text(state.language)).font(JBType.title)
                Text("Select a word slot, then tap a meaning card. You can also drag.")
                    .font(JBType.caption)
                HStack(alignment: .top, spacing: Space.x3) {
                    VStack(alignment: .leading, spacing: Space.x2) {
                        Text("Word slots").font(JBType.headline)
                        ForEach(page.wordIDs, id: \.self) { id in wordSlot(id).jbStaggered(index: page.wordIDs.firstIndex(of: id) ?? 0) }
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    Rectangle().fill(JBColor.ink.opacity(0.35)).frame(width: 1)
                    VStack(alignment: .leading, spacing: Space.x2) {
                        Text("Meaning cards").font(JBType.headline)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Space.x2), count: 3), spacing: Space.x2) {
                            ForEach(Array(availableCards(page: page).enumerated()), id: \.offset) { index, concept in
                                card(concept).jbStaggered(index: index)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                .frame(maxHeight: .infinity, alignment: .top)
                HStack {
                    if (state.save.pageAttempts[page.id] ?? 0) >= 4 {
                        Button("Show me") { state.revealCurrentPage() }.buttonStyle(JBButtonStyle(variant: .secondary))
                    }
                    Spacer()
                    Button(UIStrings.seal.text(state.language)) { state.sealJournalPage() }
                        .buttonStyle(JBButtonStyle(variant: .primary))
                        .accessibilityHint("Checks the matching and stamps the page")
                }
            }
        }
        .padding(Space.x4)
        .foregroundStyle(JBColor.ink)
        .background(JBColor.surface.ignoresSafeArea())
        .onChange(of: state.journalPageID) { _, _ in AudioDirector.shared.playPageTurn() }
    }

    private func wordSlot(_ id: String) -> some View {
        let word = Words.byID[id]!
        let selected = state.journalSelectionWordID == id
        let assigned = state.journalAssignments[id]
        return Button {
            AudioDirector.shared.playCardPickup()
            state.selectJournalWord(id)
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text(word.roman).font(JBType.headline)
                    if state.save.settings.showPOJ, let poj = word.poj { Text("POJ · \(poj)").font(JBType.micro) }
                    if let hanzi = word.hanzi, state.save.settings.showHanzi { Text(hanzi).font(JBType.caption) }
                }
                Spacer()
                Text(assigned.map(gloss) ?? "Choose a card")
                    .font(JBType.subheadlineEmphasis)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle.dashed")
                if state.journalHintWordID == id { Label("Hint", systemImage: "lightbulb") }
            }
            .padding(Space.x3)
            .foregroundStyle(JBColor.ink)
            .background(selected ? JBColor.surfaceButter : (state.journalHintWordID == id ? JBColor.surfaceMint : JBColor.surfaceRaised), in: RoundedRectangle(cornerRadius: Radius.md))
            .overlay(RoundedRectangle(cornerRadius: Radius.md).stroke(JBColor.ink, lineWidth: 1.5))
        }
        .buttonStyle(JBButtonStyle(variant: .ghost))
        .dropDestination(for: String.self) { items, _ in
            guard let raw = items.first, let concept = ConceptID(rawValue: raw) else { return false }
            AudioDirector.shared.playCardDrop()
            state.selectJournalWord(id)
            state.placeJournalCard(concept)
            return true
        }
        .accessibilityLabel("Word slot \(word.roman), assigned \(assigned.map(gloss) ?? "empty")")
    }

    private func card(_ concept: ConceptID) -> some View {
        let expected = state.journalSelectionWordID.flatMap { Words.byID[$0]?.concept }
        let correctAssignment = state.journalAssignments.contains { assignment in
            assignment.value == concept && Words.byID[assignment.key]?.concept == concept
        }
        let wrongAssignment = state.journalAssignments.contains { assignment in
            assignment.value == concept && Words.byID[assignment.key]?.concept != concept
        }
        let cardState: JBMeaningCard.State = correctAssignment ? .matched
            : (wrongAssignment ? .wrong : (expected == concept ? .selected : .neutral))
        return JBMeaningCard(title: gloss(concept), systemImage: concept.symbolName, state: cardState, action: {
            AudioDirector.shared.playCardDrop()
            state.placeJournalCard(concept)
        }, accessibilityHint: "Assigns this meaning to the selected word")
            .draggable(concept.rawValue)
    }

    private func availableCards(page: JournalPage) -> [ConceptID] {
        var values = state.clueCards
        for progress in state.save.words where progress.value.level != .unknown {
            if let concept = Words.byID[progress.key]?.concept { values.insert(concept) }
        }
        for id in page.wordIDs { if let concept = Words.byID[id]?.concept { values.insert(concept) } }
        values.formUnion(page.decoys)
        return values.sorted { $0.rawValue < $1.rawValue }
    }

    private func gloss(_ concept: ConceptID) -> String {
        Words.all.first(where: { $0.concept == concept })?.gloss.text(state.language) ?? concept.rawValue
    }
}

extension ConceptID {
    var symbolName: String {
        switch self {
        case .eat: "fork.knife"
        case .full: "face.smiling"
        case .tasty: "star.fill"
        case .pain, .leg, .head, .stomach: "cross.case"
        case .drink, .water: "drop"
        case .sleep: "moon.zzz"
        case .toilet: "figure.stand"
        case .medicine: "pills"
        case .rain: "cloud.rain"
        case .coffee, .black, .noSugar, .iced: "cup.and.saucer"
        case .home, .goHome: "house"
        case .shop, .whereQ: "storefront"
        case .thanks, .goodKind, .happy: "heart"
        case .scared, .lonely: "face.dashed"
        case .come, .me, .you, .here, .people, .already, .want, .good: "person"
        case .cold: "thermometer.snowflake"
        case .hot: "thermometer.sun"
        case .notYet: "clock"
        case .callFamily: "phone"
        }
    }
}
