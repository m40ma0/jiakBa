import Combine
import Foundation
import SpriteKit
import SwiftUI

struct GameScreen: View {
    @ObservedObject var state: GameState
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @StateObject private var holder: SceneHolder

    init(state: GameState) {
        self.state = state
        _holder = StateObject(wrappedValue: SceneHolder(state: state))
    }

    var body: some View {
        ZStack {
            SpriteView(scene: holder.scene, options: [.ignoresSiblingOrder])
                .ignoresSafeArea()
                .accessibilityHidden(true)
                .onTapGesture(coordinateSpace: .local) { location in
                    holder.scene.handleWorldTap(at: holder.scene.convertPoint(fromView: location))
                }
                .onChange(of: state.worldHour) { _, hour in holder.scene.updateTime(hour: hour) }
                .onChange(of: state.weather) { _, weather in holder.scene.updateWeather(weather) }
                .onChange(of: state.save.memories) { _, memories in holder.scene.updateMemories(memories) }
                .onChange(of: state.save.garden) { _, plants in holder.scene.updateGarden(plants) }
                .onChange(of: state.save.breakfast.streak) { _, streak in holder.scene.updateBreakfastStreak(streak) }
            GeometryReader { proxy in
                let exploreIsVisible = state.showExplorePanel || state.debugExploreOverride
                VStack(spacing: 8) {
                    GameHUD(state: state, holder: holder)
                    Spacer(minLength: 0)
                    HStack(alignment: .bottom, spacing: 12) {
                        if exploreIsVisible {
                            ExplorePanel(state: state, holder: holder)
                                .frame(width: min(310, proxy.size.width * 0.28), height: min(390, proxy.size.height * 0.70))
                        }
                        ScrollView(.vertical) {
                            Group {
                                if state.save.prologueCompleted { ChapterOneView(state: state) }
                                else { PrologueStoryView(state: state) }
                            }
                            .frame(maxWidth: 920)
                            .frame(maxWidth: .infinity, alignment: .center)
                        }
                        .frame(maxWidth: exploreIsVisible ? .infinity : 920)
                        .frame(height: min(230, proxy.size.height * 0.30))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 14)
            }
            if state.save.settings.soundCues, let cue = state.soundCue {
                SoundCueOverlay(text: cue)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, 76)
                    .padding(.leading, 18)
                    .accessibilityAddTraits(.updatesFrequently)
                    .transition(.opacity)
                    .task(id: cue) {
                        try? await Task.sleep(for: .seconds(2))
                        guard !Task.isCancelled else { return }
                        withAnimation(.easeOut(duration: 0.45)) {
                            if state.soundCue == cue { state.soundCue = nil }
                        }
                    }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: state.soundCue)
        .background(Palette.night)
        .onAppear {
            state.showExplorePanel = Platform.shouldShowExplorePanel
            ArtFactory.prewarm()
            holder.scene.updateMemories(state.save.memories)
            holder.scene.updateGarden(state.save.garden)
            holder.scene.updateBreakfastStreak(state.save.breakfast.streak)
            holder.scene.resumeAudio()
            holder.scene.systemReduceMotion = systemReduceMotion
            syncStoryWorld(holder: holder)
        }
        .onDisappear { holder.scene.stopAudio() }
        .onChange(of: state.save.prologueBeat) { _, _ in syncStoryWorld(holder: holder) }
        .onChange(of: systemReduceMotion) { _, enabled in holder.scene.systemReduceMotion = enabled }
        .onChange(of: state.save.prologueCompleted) { _, completed in
            if completed { holder.scene.goTo(.kopitiam) }
        }
        .onChange(of: state.save.chapterOneBeat) { _, beat in
            if state.save.prologueCompleted {
                holder.scene.goTo(ChapterOne.beats[min(beat, ChapterOne.beats.count - 1)].zone)
            }
        }
        .onChange(of: state.requestedZone) { _, zone in
            guard let zone else { return }
            holder.scene.goTo(zone)
            state.requestedZone = nil
        }
        .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
            if state.save.settings.realTimeClock && state.save.prologueCompleted { state.worldHour = WorldClock.currentHour }
        }
        .onReceive(NotificationCenter.default.publisher(for: Platform.voiceOverStatusDidChangeNotification)) { _ in
            state.showExplorePanel = Platform.shouldShowExplorePanel
        }
        .onReceive(NotificationCenter.default.publisher(for: Platform.switchControlStatusDidChangeNotification)) { _ in
            state.showExplorePanel = Platform.shouldShowExplorePanel
        }
    }

    private func syncStoryWorld(holder: SceneHolder) {
        if state.save.prologueCompleted {
            let index = min(max(state.save.chapterOneBeat, 0), ChapterOne.beats.count - 1)
            holder.scene.goTo(ChapterOne.beats[index].zone)
            return
        }
        let beat = Prologue.beats[min(max(state.save.prologueBeat, 1), Prologue.beats.count - 1)]
        holder.scene.goTo(beat.zone)
        let storyHours: [Double] = [18, 18.2, 18.5, 18.7, 18.9, 21, 21.3, 6, 6.2]
        state.worldHour = storyHours[min(max(state.save.prologueBeat, 1), storyHours.count - 1)]
        if state.save.prologueBeat == 1 { state.playStormSequence() }
        if beat.id == "memory", state.save.flags.insert("stallMemorySeen").inserted {
            state.save.completedMoments.insert("m_prologue")
            holder.scene.playMemoryFlashback()
        }
    }
}

private struct GameHUD: View {
    @ObservedObject var state: GameState
    let holder: SceneHolder

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
            Button { state.route = .title } label: { Label("Title", systemImage: "house.fill") }
                .accessibilityLabel("Return to title")
            Label("Warmth \(state.save.warmth)", systemImage: "lantern.fill")
                .padding(.horizontal, 10)
                .accessibilityLabel("Ah Ma's warmth \(state.save.warmth)")
            Button { state.open(.phone) } label: { Label("Phone", systemImage: "iphone") }
            Button { state.open(.journal) } label: { Label("Journal", systemImage: "book.closed") }
            Button { state.open(.talkBoard) } label: { Label("Talk Board", systemImage: "rectangle.3.group") }
            Button { state.open(.ear) } label: { Label("Ear", systemImage: "waveform") }
            Button { holder.scene.moveRelative(-1) } label: { Image(systemName: "arrow.left") }
                .keyboardShortcut(.leftArrow)
                .accessibilityLabel("Walk to the previous place")
            Button { holder.scene.moveRelative(1) } label: { Image(systemName: "arrow.right") }
                .keyboardShortcut(.rightArrow)
                .accessibilityLabel("Walk to the next place")
            Menu {
                ForEach(ZoneID.allCases, id: \.self) { zone in
                    Button(zone.displayName) { holder.scene.goTo(zone) }
                }
            } label: { Label("Go to", systemImage: "map") }
            .accessibilityLabel("Go to a place")
            Button { state.showExplorePanel.toggle() } label: { Image(systemName: "accessibility") }
                .accessibilityLabel(state.showExplorePanel ? "Hide Explore panel" : "Show Explore panel")
            }
            .font(.subheadline.weight(.semibold))
            .padding(10)
            .foregroundStyle(Palette.ink)
            .tint(Palette.ink)
            .background(Palette.paper, in: RoundedRectangle(cornerRadius: 15))
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Palette.ink, lineWidth: 1.5))
            .contentShape(RoundedRectangle(cornerRadius: 15))
        }
        .scrollIndicators(.hidden)
        .onTapGesture { }
    }
}

private struct PrologueStoryView: View {
    @ObservedObject var state: GameState
    private var beatIndex: Int { min(max(state.save.prologueBeat, 1), Prologue.beats.count - 1) }
    private var beat: PrologueBeat { Prologue.beats[beatIndex] }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                if !beat.time.isEmpty { Text(beat.time).font(.caption.weight(.bold)).foregroundStyle(Palette.teal) }
                Spacer()
                Text("PROLOGUE").font(.caption2.weight(.black)).tracking(1.3)
            }
            Text(beat.title.text(state.language)).font(.title2.bold()).minimumScaleFactor(0.8)
            Text(beat.caption.text(state.language)).font(.body).fixedSize(horizontal: false, vertical: true)
            if let id = beat.utteranceID, let utterance = Utterances.byID[id] {
                DialogueView(state: state, utterance: utterance)
            }
            beatControls
            HStack {
                Button("Skip this beat") { state.advancePrologue() }
                    .font(.body.weight(.semibold))
                    .accessibilityHint("Moves to the next story beat")
                Spacer()
                Button(beatIndex == Prologue.beats.count - 1 ? "Continue: Chapter 1" : "Continue") {
                    if beatIndex == Prologue.beats.count - 1 { state.advancePrologue() }
                    else { state.advancePrologue() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canContinue)
                .accessibilityHint(canContinue ? "Advances the story" : "Complete the greeting and talk board first")
            }
        }
        .padding(16)
        .foregroundStyle(Palette.ink)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Palette.ink, lineWidth: 2))
        .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
        .frame(maxWidth: 920)
        .contentShape(RoundedRectangle(cornerRadius: 22))
        .onTapGesture { }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var beatControls: some View {
        switch beatIndex {
        case 3:
            Text(EnglishLines.byID["j01"]!.text.text(state.language))
                .font(.subheadline)
                .padding(10)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 10))
        case 4:
            if state.save.sealedPages.contains("pg_greeting") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Talk Board · choose a reply").font(.headline)
                    ResponseButton(state: state, responseID: "r01")
                    if state.playedResponseIDs.contains("r01"), let afterGreeting = Utterances.byID["u_p03"] {
                        DialogueView(state: state, utterance: afterGreeting)
                        if state.save.words["w_makan"]?.level == .mastered {
                            Label("Shared word! makan means eat", systemImage: "sparkles")
                                .font(.subheadline.bold())
                                .padding(8)
                                .foregroundStyle(Palette.ink)
                                .background(Palette.mint, in: RoundedRectangle(cornerRadius: 10))
                        } else {
                            Button("I understand makan") { state.markSharedWordLearned("w_makan") }
                                .buttonStyle(.bordered)
                        }
                    }
                }
            }
        case 5:
            Button {
                state.open(.ear)
            } label: { Label("Listen to Ah Ma's clip", systemImage: "waveform") }
                .buttonStyle(.bordered)
                .accessibilityHint("Uses an installed on-device model; no microphone is requested in the Prologue")
            if let message = state.earMessage { Text(message).font(.caption).foregroundStyle(Palette.rust) }
        case 6:
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    ResponseButton(state: state, responseID: "r02")
                    ResponseButton(state: state, responseID: "r03")
                }
                if state.playedResponseIDs.isSuperset(of: ["r02", "r03"]), let reply = Utterances.byID["u_p05"] {
                    DialogueView(state: state, utterance: reply)
                    Text(UIStrings.n01.text(state.language)).font(.subheadline)
                }
            }
        case 7:
            VStack(alignment: .leading, spacing: 8) {
                Text("Memory unlocked: Ah Ma's stall")
                    .font(.headline)
                    .padding(10)
                    .background(Palette.butter, in: RoundedRectangle(cornerRadius: 10))
                Text(EnglishLines.byID["n01"]!.text.text(state.language)).font(.subheadline)
            }
        case 8:
            VStack(alignment: .leading, spacing: 6) {
                Text("In 2026, 21.4% of Singapore citizens were 65 or older.").font(.caption)
                Text("Chinese dialects were the main home language for 8.7% of residents in 2020, down from 23.8% in 2000.").font(.caption)
                Text("Jiak Ba? turns the words families need into a world to learn in and a Talk Board for real life.")
                    .font(.subheadline.weight(.semibold))
                Button("Open Real Life Mode") { state.route = .realLife }
                    .buttonStyle(.bordered)
            }
        default:
            EmptyView()
        }
    }

    private var canContinue: Bool {
        if beatIndex == 4 {
            return state.save.sealedPages.contains("pg_greeting")
                && state.playedResponseIDs.contains("r01")
                && state.save.words["w_makan"]?.level == .mastered
        }
        if beatIndex == 6 { return state.playedResponseIDs.contains("r02") && state.playedResponseIDs.contains("r03") }
        return true
    }

}

private struct ResponseButton: View {
    @ObservedObject var state: GameState
    let responseID: String
    private var response: Response { Responses.byID[responseID]! }

    var body: some View {
        Button {
            state.playResponse(responseID)
        } label: {
            VStack(spacing: 3) {
                Text(response.meaning.text(state.language)).font(.headline)
                Text(responseID.uppercased()).font(.caption2.weight(.bold))
            }
            .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityLabel("\(response.meaning.text(state.language)), \(responseID)")
        .accessibilityHint("Plays a family recording if one is installed; otherwise a labelled placeholder sound")
    }
}

private struct ChapterOneView: View {
    @ObservedObject var state: GameState
    @State private var selected: Set<ConceptID> = []

    var body: some View {
        let index = min(state.save.chapterOneBeat, ChapterOne.beats.count - 1)
        let beat = ChapterOne.beats[index]
        VStack(alignment: .leading, spacing: 10) {
            HStack { Text("CHAPTER 1").font(.caption2.weight(.black)); Spacer(); Text("\(index + 1) / \(ChapterOne.beats.count)").font(.caption) }
            Text(beat.title.text(state.language)).font(.title2.bold())
            Text(beat.caption.text(state.language)).font(.body).fixedSize(horizontal: false, vertical: true)
            if let id = beat.utteranceID, let utterance = Utterances.byID[id] { DialogueView(state: state, utterance: utterance) }
            chapterAction(index: index)
            if state.save.flags.contains("chapter1Complete") {
                Text("Daily Breakfast is ready. The corridor garden grows when you mark a real-life challenge done.")
                    .font(.subheadline.weight(.semibold))
                Button("Open Daily Breakfast") {
                    state.requestedZone = .kitchen
                    state.open(.daily)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(16)
        .foregroundStyle(Palette.ink)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Palette.ink, lineWidth: 2))
        .frame(maxWidth: 920)
        .contentShape(RoundedRectangle(cornerRadius: 22))
        .onTapGesture { }
    }

    @ViewBuilder private func chapterAction(index: Int) -> some View {
        switch index {
        case 0:
            VStack(alignment: .leading, spacing: 8) {
                Text(EnglishLines.byID["j02"]!.text.text(state.language)).font(.caption)
                Text("Build: Kopi-O kosong peng").font(.headline)
                HStack { orderCard(.coffee, "Kopi"); orderCard(.black, "O / black"); orderCard(.noSugar, "Kosong"); orderCard(.iced, "Peng") }
                Button("Place the order") {
                    state.save.selectedKopiOrder = selected
                    state.submitKopiOrder()
                    selected.removeAll()
                }.buttonStyle(.borderedProminent)
                Text("Kopi-O kosong peng: iced black coffee, no sugar.").font(.caption)
            }
        case 1:
            Button("Leave a tissue packet to chope the table") { state.advanceChapter() }.buttonStyle(.borderedProminent)
        case 2:
            VStack(alignment: .leading, spacing: 8) {
                if let rajan = Utterances.byID["u_c05"] { DialogueView(state: state, utterance: rajan) }
                Button("Mark shared words") {
                    state.markSharedWordLearned("w_makan")
                }.buttonStyle(.bordered)
                Button("Continue") { state.advanceChapter() }.buttonStyle(.borderedProminent)
            }
        case 3:
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Button("Validate: tell me about your stall") { state.chooseCare(.validate) }
                    Button("Redirect: let's have kopi") { state.chooseCare(.redirect) }
                    Button("Contradict") { state.chooseCare(.contradict) }
                }
                .buttonStyle(.bordered)
                if state.save.flags.contains("careContradicted"), let line = EnglishLines.byID["k01"] {
                    Text(line.text.text(state.language)).font(.caption)
                }
            }
        case 4:
            VStack(alignment: .leading, spacing: 8) {
                Text("Memory unlocked · Ah Ma's stall, 1968").font(.headline)
                Text("The faces come back: customers around the kopitiam table, steam rising from the wok.")
                if state.save.flags.contains("careContradicted"), let line = EnglishLines.byID["k01"] {
                    Text(line.text.text(state.language)).font(.caption)
                }
                Button("Add a family memory") { state.open(.memories) }.buttonStyle(.bordered)
                Button("Remember the stall") { state.advanceChapter() }.buttonStyle(.borderedProminent)
            }
        default:
            Button(index == ChapterOne.beats.count - 1 ? "Finish Chapter 1" : "Remember the stall") {
                state.advanceChapter()
            }
            .buttonStyle(.borderedProminent)
            if let hint = state.chapterHint { Text(hint).font(.caption) }
        }
    }

    private func orderCard(_ concept: ConceptID, _ label: String) -> some View {
        Button {
            if selected.contains(concept) { selected.remove(concept) } else { selected.insert(concept) }
        } label: {
            Label(label, systemImage: selected.contains(concept) ? "checkmark.circle.fill" : "circle")
                .font(.caption.weight(.semibold))
                .padding(9)
                .foregroundStyle(Palette.ink)
                .background(selected.contains(concept) ? Palette.mint : Color.white, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(label), \(selected.contains(concept) ? "selected" : "not selected")")
    }
}
