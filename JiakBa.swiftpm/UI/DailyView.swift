import Foundation
import SwiftUI

struct DailyView: View {
    @ObservedObject var state: GameState

    private var dailyUtterance: Utterance? {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: state.simulationDate) ?? 0
        let index = abs(day) % DailyBreakfast.utteranceIDs.count
        return Utterances.byID[DailyBreakfast.utteranceIDs[index]]
    }

    private var due: [String] {
        let candidates = DailyBreakfast.utteranceIDs.compactMap { Utterances.byID[$0] }
            .flatMap { $0.tokens }.compactMap { token -> String? in if case let .word(id) = token { return id }; return nil }
        var seen: Set<String> = []
        let distinctCandidates = candidates.filter { seen.insert($0).inserted }
        let knownFromPages = Set(Pages.all.filter { state.save.sealedPages.contains($0.id) }.flatMap { $0.wordIDs + $0.preRevealed })
        let knownCandidates = distinctCandidates.filter { id in
            (state.save.words[id]?.level ?? .unknown) != .unknown || knownFromPages.contains(id)
        }
        let scheduledReviews = SpacedRepetition.dueIDs(in: state.save.words, today: state.simulationDate)
        let dueSet = Set(scheduledReviews)
        let fallbackReviews = knownCandidates.filter { !dueSet.contains($0) }
        let reviewIDs = Array((scheduledReviews + fallbackReviews).prefix(4))
        let reviewSet = Set(reviewIDs)
        let newWords = distinctCandidates.filter { id in
            !reviewSet.contains(id) && (state.save.words[id]?.level ?? .unknown) == .unknown && !knownFromPages.contains(id)
        }
        return reviewIDs + Array(newWords.prefix(1))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Daily Breakfast").font(.largeTitle.bold())
            Text("A gentle review of words that are due, with one new phrase when available.")
            if let dailyUtterance { DialogueView(state: state, utterance: dailyUtterance) }
            HStack {
                Label("Breakfasts with Ah Ma: \(state.save.breakfast.streak)", systemImage: "cup.and.saucer")
                Spacer()
                Text("Total \(state.save.breakfast.total)")
            }
            ForEach(due, id: \.self) { id in
                if let word = Words.byID[id] {
                    VStack(alignment: .leading, spacing: 8) {
                        Button { state.hearDailyWord(id) } label: {
                            HStack {
                                Text(word.roman).font(.headline)
                                Spacer()
                                Text(word.gloss.text(state.language))
                                Image(systemName: "speaker.wave.2")
                            }
                            .padding(12)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Hear review phrase: \(word.gloss.text(state.language)), Hokkien draft \(word.roman)")
                        HStack {
                            Button("Got it") { state.markReviewCorrect(id) }.buttonStyle(.borderedProminent)
                            Button("Practice again") { state.markReviewAgain(id) }.buttonStyle(.bordered)
                        }
                    }
                }
            }
            Button("Breakfast done") { state.completeBreakfast() }.buttonStyle(.borderedProminent)
            Text("Real-Life Challenge").font(.title2.bold())
            ForEach(Array(DailyBreakfast.challenges.enumerated()), id: \.offset) { index, challenge in
                Button {
                    state.completeChallenge("challenge_\(index)")
                } label: {
                    Label(challenge.text(state.language), systemImage: state.challengeComplete("challenge_\(index)") ? "checkmark.circle.fill" : "leaf")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                }
                .buttonStyle(.bordered)
            }
            Text("Corridor garden · \(state.save.garden.count) pots")
                .font(.headline)
            HStack {
                ForEach(Array(state.save.garden.enumerated()), id: \.element.id) { _, plant in
                    VStack(spacing: 3) {
                        Image(systemName: plant.growth > 2 ? "tree.fill" : "leaf.fill")
                            .font(.title2)
                            .foregroundStyle(Palette.green)
                        Text("\(plant.growth + 1)").font(.caption2)
                    }
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(Palette.butter.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
                }
            }
            if Tuning.debugEnabled {
                Button("Debug: advance a day") {
                    state.advanceDebugDay()
                }.font(.caption)
            }
        }
        .padding(18)
        .foregroundStyle(Palette.ink)
        .background(Palette.paper.ignoresSafeArea())
    }
}

struct CareHelpView: View {
    var body: some View {
        List {
            Section("Kak Wati's care tips · draft") {
                ForEach(Array(CareTips.all.enumerated()), id: \.offset) { index, tip in
                    Text("\(index + 1). \(tip.en)")
                }
            }
            Section {
                Text("These are communication reminders, not medical advice. For individual care concerns, speak with the person's care team.")
                Link("HealthHub · Supporting a person with dementia", destination: URL(string: "https://www.healthhub.sg/programmes/mindsg/caring-for-others/my-elderly-parent-managing-dementia")!)
                Link("Dementia Singapore · Redirecting the dementia brain", destination: URL(string: "https://dementia.org.sg/blog/2018/08/17/redirecting-the-dementia-brain/")!)
            }
        }
        .navigationTitle("Care tips")
    }
}
