import SwiftUI

struct JournalView: View {
    @ObservedObject var state: GameState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Siti's Decipher Journal").font(.largeTitle.bold())
            Picker("Page", selection: $state.journalPageID) {
                ForEach(Pages.all) { page in Text(page.title.text(state.language)).tag(page.id) }
            }
            .pickerStyle(.menu)
            if let page = Pages.all.first(where: { $0.id == state.journalPageID }) {
                Text(page.title.text(state.language)).font(.title2.bold())
                Text("Tap a word slot, then tap a meaning card. You can also drag a card onto a slot.")
                    .font(.subheadline)
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(page.wordIDs, id: \.self) { id in wordSlot(id) }
                        Text("Meaning cards").font(.headline).padding(.top, 8)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                            ForEach(availableCards(page: page), id: \.self) { concept in card(concept) }
                        }
                    }
                }
                HStack {
                    if (state.save.pageAttempts[page.id] ?? 0) >= 4 {
                        Button("Show me") { state.revealCurrentPage() }.buttonStyle(.bordered)
                    }
                    Spacer()
                    Button(UIStrings.seal.text(state.language)) { state.sealJournalPage() }
                        .buttonStyle(.borderedProminent)
                        .accessibilityHint("Checks the matching and stamps the page")
                }
            }
        }
        .padding(20)
        .background(Palette.paper.ignoresSafeArea())
    }

    private func wordSlot(_ id: String) -> some View {
        let word = Words.byID[id]!
        let selected = state.journalSelectionWordID == id
        let assigned = state.journalAssignments[id]
        return Button { state.selectJournalWord(id) } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text(word.roman).font(.headline)
                    if state.save.settings.showPOJ, let poj = word.poj { Text("POJ · \(poj)").font(.caption2) }
                    if let hanzi = word.hanzi, state.save.settings.showHanzi { Text(hanzi).font(.caption) }
                }
                Spacer()
                Text(assigned.map(gloss) ?? "Choose a card")
                    .font(.subheadline.weight(.semibold))
                Image(systemName: selected ? "checkmark.circle.fill" : "circle.dashed")
                if state.journalHintWordID == id { Label("Hint", systemImage: "lightbulb") }
            }
            .padding(12)
            .background(selected ? Palette.butter : (state.journalHintWordID == id ? Palette.mint : Color.white), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Palette.ink, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .dropDestination(for: String.self) { items, _ in
            guard let raw = items.first, let concept = ConceptID(rawValue: raw) else { return false }
            state.selectJournalWord(id)
            state.placeJournalCard(concept)
            return true
        }
        .accessibilityLabel("Word slot \(word.roman), assigned \(assigned.map(gloss) ?? "empty")")
    }

    private func card(_ concept: ConceptID) -> some View {
        Button { state.placeJournalCard(concept) } label: {
            VStack(spacing: 6) {
                Image(systemName: concept.symbolName).font(.title2)
                Text(gloss(concept)).font(.subheadline.bold()).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 84)
            .padding(8)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(Palette.ink, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .draggable(concept.rawValue)
        .accessibilityLabel("Meaning card: \(gloss(concept))")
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
        case .eat, .full, .tasty: "takeoutbag.and.cup.and.straw"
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
