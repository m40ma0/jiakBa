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
        GeometryReader { viewport in
        ZStack {
            SpriteView(scene: holder.scene, options: [.ignoresSiblingOrder])
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .accessibilityHidden(true)
                .onTapGesture(coordinateSpace: .local) { location in
                    guard !isOverlayTap(location, viewport: viewport.size) else { return }
                    state.notePrologueInteraction()
                    holder.scene.handleWorldTap(at: holder.scene.convertPoint(fromView: location))
                }
                .onChange(of: state.worldHour) { _, hour in holder.scene.updateTime(hour: hour) }
                .onChange(of: state.weather) { _, weather in holder.scene.updateWeather(weather) }
                .onChange(of: state.save.memories) { _, memories in holder.scene.updateMemories(memories) }
                .onChange(of: state.save.garden) { _, plants in holder.scene.updateGarden(plants) }
                .onChange(of: state.save.breakfast.streak) { _, streak in holder.scene.updateBreakfastStreak(streak) }
            GeometryReader { proxy in
                let exploreIsVisible = state.showExplorePanel || state.debugExploreOverride
                VStack(spacing: Space.x2) {
                    GameHUD(state: state, holder: holder)
                    Spacer(minLength: 0)
                    HStack(alignment: .bottom, spacing: Space.x3) {
                        if exploreIsVisible {
                            ExplorePanel(state: state, holder: holder)
                                .frame(width: min(310, proxy.size.width * 0.28), height: min(390, proxy.size.height * 0.70))
                        }
                        Group {
                            if state.save.prologueCompleted {
                                ScrollView(.vertical) { ChapterOneView(state: state) }
                            } else {
                                PrologueStoryView(state: state, holder: holder) {
                                    advancePrologue(holder: holder)
                                }
                            }
                        }
                        .frame(maxWidth: exploreIsVisible ? .infinity : 920)
                        .frame(height: min(230, proxy.size.height * 0.30))
                    }
                }
                .padding(.horizontal, Space.x4)
                .padding(.top, Space.x2)
                .padding(.bottom, Space.x4)
            }
            if state.save.settings.soundCues, let cue = state.soundCue {
                SoundCueOverlay(text: cue)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, JBLayout.soundCueTopOffset)
                    .padding(.leading, Space.x4)
                    .accessibilityAddTraits(.updatesFrequently)
                    .transition(Motion.overlayTransition(reduceMotion: reduceMotionForUI, edge: .top))
                    .task(id: cue) {
                        try? await Task.sleep(for: .seconds(2))
                        guard !Task.isCancelled else { return }
                        withAnimation(Motion.snappy(reduceMotion: reduceMotionForUI)) {
                            if state.soundCue == cue { state.soundCue = nil }
                        }
                    }
            }
        }
        .animation(Motion.gentle(reduceMotion: reduceMotionForUI), value: state.soundCue)
        .background(JBColor.nightSky)
        .onAppear {
            state.showExplorePanel = Platform.shouldShowExplorePanel
            ArtFactory.prewarm()
            holder.scene.updateMemories(state.save.memories)
            holder.scene.updateGarden(state.save.garden)
            holder.scene.updateBreakfastStreak(state.save.breakfast.streak)
            holder.scene.onPlayerArrival = { zone, previousZone, beatIndex in
                guard !state.save.prologueCompleted,
                      beatIndex == state.save.prologueBeat,
                      state.canAdvancePrologue,
                      Prologue.beats.indices.contains(beatIndex + 1),
                      previousZone != zone,
                      Prologue.beats[beatIndex].zone != zone,
                      Prologue.beats[beatIndex + 1].zone == zone else { return }
                state.advancePrologue()
            }
            holder.scene.resumeAudio()
            holder.scene.systemReduceMotion = systemReduceMotion
            syncStoryWorld(holder: holder)
        }
        .onDisappear {
            holder.scene.onPlayerArrival = nil
            holder.scene.stopAudio()
        }
        .onChange(of: state.save.prologueBeat) { _, _ in syncStoryWorld(holder: holder) }
        .onChange(of: systemReduceMotion) { _, enabled in holder.scene.systemReduceMotion = enabled }
        .onChange(of: state.save.prologueCompleted) { _, completed in
            if completed { holder.scene.waitPlayerAt(.kopitiam) }
        }
        .onChange(of: state.save.chapterOneBeat) { _, beat in
            if state.save.prologueCompleted {
                holder.scene.waitPlayerAt(ChapterOne.beats[min(beat, ChapterOne.beats.count - 1)].zone)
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
    }

    private func isOverlayTap(_ point: CGPoint, viewport: CGSize) -> Bool {
        if point.y < 120 || point.y > viewport.height * 0.66 { return true }
        let exploreVisible = state.showExplorePanel || state.debugExploreOverride
        return exploreVisible && point.x < min(340, viewport.width * 0.32) && point.y > viewport.height * 0.25
    }

    private var reduceMotionForUI: Bool {
        systemReduceMotion || state.save.settings.reduceMotionOverride
    }

    private func syncStoryWorld(holder: SceneHolder) {
        if state.save.prologueCompleted {
            let index = min(max(state.save.chapterOneBeat, 0), ChapterOne.beats.count - 1)
            holder.scene.waitPlayerAt(ChapterOne.beats[index].zone)
            return
        }
        let beat = Prologue.beats[min(max(state.save.prologueBeat, 1), Prologue.beats.count - 1)]
        holder.scene.waitPlayerAt(beat.zone)
        let storyHours: [Double] = [18, 18.2, 18.5, 18.7, 18.9, 21, 21.3, 6, 6.2]
        state.worldHour = storyHours[min(max(state.save.prologueBeat, 1), storyHours.count - 1)]
        if state.save.prologueBeat == 1 { state.playStormSequence() }
        if beat.id == "memory", state.save.flags.insert("stallMemorySeen").inserted {
            state.save.completedMoments.insert("m_prologue")
            holder.scene.playMemoryFlashback()
        }
    }

    private func advancePrologue(holder: SceneHolder) {
        guard state.save.prologueBeat < Prologue.beats.count - 1 else {
            state.advancePrologue()
            return
        }
        let nextBeat = Prologue.beats[state.save.prologueBeat + 1]
        holder.scene.waitPlayerAt(nextBeat.zone) {
            guard state.save.prologueBeat < Prologue.beats.count - 1,
                  Prologue.beats[state.save.prologueBeat + 1].zone == nextBeat.zone else { return }
            state.advancePrologue()
        }
    }
}

private struct GameHUD: View {
    @ObservedObject var state: GameState
    let holder: SceneHolder
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @State private var warmthPulse = false

    var body: some View {
        JBHUD(expanded: { controls(compact: false) }, compact: { controls(compact: true) })
            .onChange(of: state.save.warmth) { oldValue, newValue in warmthDidChange(from: oldValue, to: newValue) }
    }

    @ViewBuilder private func controls(compact: Bool) -> some View {
        HStack(spacing: Space.x2) {
            hudButton("Title", icon: "house.fill", compact: compact, accessibility: "Return to title") { state.route = .title }
            Group {
                if compact { Image(systemName: "lantern.fill").accessibilityLabel("Warmth") }
                else { Label("Warmth \(state.save.warmth)", systemImage: "lantern.fill") }
            }
                .scaleEffect(warmthPulse ? 1.14 : 1)
                .shadow(color: warmthPulse ? JBColor.warmGlow : .clear, radius: warmthPulse ? Space.x4 : 0)
                .accessibilityLabel("Ah Ma's warmth \(state.save.warmth)")
                .contentTransition(reduceMotion ? .opacity : .numericText())
                .animation(Motion.gentle(reduceMotion: reduceMotion), value: state.save.warmth)
                .symbolEffect(.pulse, value: state.save.warmth)
            hudButton("Phone", icon: "iphone", compact: compact) { state.open(.phone) }
            hudButton("Journal", icon: "book.closed", compact: compact) { state.open(.journal) }
            hudButton("Talk Board", icon: "rectangle.3.group", compact: compact) { state.open(.talkBoard) }
            hudButton("Ear", icon: "waveform", compact: compact) { state.open(.ear) }
            hudButton("Previous", icon: "arrow.left", compact: compact, accessibility: "Walk to the previous place") { holder.scene.moveRelative(-1) }
                .keyboardShortcut(.leftArrow)
            hudButton("Next", icon: "arrow.right", compact: compact, accessibility: "Walk to the next place") { holder.scene.moveRelative(1) }
                .keyboardShortcut(.rightArrow)
            Menu {
                ForEach(ZoneID.allCases, id: \.self) { zone in
                    Button(zone.displayName) {
                        state.notePrologueInteraction()
                        holder.scene.goTo(zone)
                    }
                }
            } label: { hudLabel("Go to", icon: "map", compact: compact) }
            .accessibilityLabel("Go to a place")
            .buttonStyle(JBButtonStyle(variant: .ghost))
            hudButton("Explore", icon: "accessibility", compact: compact, accessibility: state.showExplorePanel ? "Hide Explore panel" : "Show Explore panel") { state.showExplorePanel.toggle() }
        }
        .font(JBType.captionEmphasis)
    }

    private func hudButton(_ title: String, icon: String, compact: Bool, accessibility: String? = nil, action: @escaping () -> Void) -> some View {
        Button {
            state.notePrologueInteraction()
            action()
        } label: {
            hudLabel(title, icon: icon, compact: compact)
        }
        .accessibilityLabel(accessibility ?? title)
        .accessibilityHint(compact ? title : "")
        .buttonStyle(JBButtonStyle(variant: .ghost))
    }

    @ViewBuilder private func hudLabel(_ title: String, icon: String, compact: Bool) -> some View {
        if compact { Label(title, systemImage: icon).labelStyle(.iconOnly) }
        else { Label(title, systemImage: icon) }
    }

    private var reduceMotion: Bool {
        systemReduceMotion || state.save.settings.reduceMotionOverride
    }

    private func warmthDidChange(from oldValue: Int, to newValue: Int) {
        guard newValue > oldValue else { return }
        Haptics.soft()
        AudioDirector.shared.playLantern()
        withAnimation(Motion.bouncy(reduceMotion: reduceMotion)) { warmthPulse = true }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(550))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.snappy(reduceMotion: reduceMotion)) { warmthPulse = false }
        }
    }
}

private struct PrologueStoryView: View {
    @ObservedObject var state: GameState
    let holder: SceneHolder
    let onAdvance: () -> Void
    private var beatIndex: Int { min(max(state.save.prologueBeat, 1), Prologue.beats.count - 1) }
    private var beat: PrologueBeat { Prologue.beats[beatIndex] }

    var body: some View {
        JBStoryCard(header: {
            HStack {
                Text(beat.title.text(state.language)).font(JBType.headline).lineLimit(1).minimumScaleFactor(0.75)
                Spacer(minLength: Space.x2)
                Text("PROLOGUE").font(JBType.microEmphasis).tracking(Space.x1 / 3)
            }
        }, middle: {
            VStack(alignment: .leading, spacing: Space.x2) {
                    Text(beat.caption.text(state.language)).font(JBType.body).fixedSize(horizontal: false, vertical: true)
                    if let id = beat.utteranceID, let utterance = Utterances.byID[id] {
                        DialogueView(state: state, utterance: utterance, autoplay: true, onAutoAdvance: {
                            guard id != "u_p02", id != "u_p05",
                                  state.save.prologueBeat == beatIndex,
                                  state.canAdvancePrologue else { return }
                            onAdvance()
                        }, scene: holder.scene)
                    }
                    middleContent
            }
        }, pinned: {
            pinnedReplies
        }, footer: {
            HStack {
                JBButton(variant: .secondary, action: {
                    state.notePrologueInteraction()
                    onAdvance()
                }) { Label("Skip this beat", systemImage: "forward.end") }
                    .accessibilityHint("Moves to the next story beat")
                Spacer()
                JBButton(variant: .primary, action: {
                    state.notePrologueInteraction()
                    onAdvance()
                }) { Text(beatIndex == Prologue.beats.count - 1 ? "Continue: Chapter 1" : "Continue") }
                    .disabled(!state.canAdvancePrologue)
                    .accessibilityHint(state.canAdvancePrologue ? "Advances the story" : "Complete the greeting and talk board first")
            }
        })
        .contentShape(RoundedRectangle(cornerRadius: Radius.xl))
        .onTapGesture { }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var middleContent: some View {
        switch beatIndex {
        case 3:
            Text(EnglishLines.byID["j01"]!.text.text(state.language))
                .font(JBType.subheadline)
                .padding(Space.x3)
                .background(JBColor.surfaceRaised, in: RoundedRectangle(cornerRadius: Radius.md))
        case 4:
            let responseID = state.playedResponseIDs.contains("r01") ? "r01" : "r16"
            let response = Responses.byID[responseID]
            let replyDelay = response.map {
                AudioDirector.shared.duration(for: $0.audioID ?? responseID, caption: $0.meaning.text(state.language)) + 0.12
            } ?? 0.12
            if state.save.sealedPages.contains("pg_greeting"),
               (state.playedResponseIDs.contains("r01") || state.playedResponseIDs.contains("r16")),
               let afterGreeting = Utterances.byID["u_p03"] {
                DialogueView(state: state, utterance: afterGreeting, autoplay: true, autoplayDelay: replyDelay, onAutoAdvance: {
                    guard state.save.prologueBeat == beatIndex, state.canAdvancePrologue else { return }
                    onAdvance()
                }, scene: holder.scene)
            }
        case 5:
            Button {
                state.notePrologueInteraction()
                state.open(.ear)
            } label: { Label("Listen to Ah Ma's clip", systemImage: "waveform") }
                .buttonStyle(JBButtonStyle(variant: .secondary))
                .accessibilityHint("Uses an installed on-device model; no microphone is requested in the Prologue")
            if let message = state.earMessage { Text(message).font(JBType.caption).foregroundStyle(JBColor.accentRust) }
        case 6:
            let replyDelay = ["r02", "r03"].compactMap { id -> TimeInterval? in
                guard let response = Responses.byID[id] else { return nil }
                return AudioDirector.shared.duration(for: response.audioID ?? id, caption: response.meaning.text(state.language))
            }.max().map { $0 + 0.12 } ?? 0.12
            if state.playedResponseIDs.isSuperset(of: ["r02", "r03"]), let reply = Utterances.byID["u_p05"] {
                DialogueView(state: state, utterance: reply, autoplay: true, autoplayDelay: replyDelay, onAutoAdvance: {
                    guard state.save.prologueBeat == beatIndex, state.canAdvancePrologue else { return }
                    onAdvance()
                }, scene: holder.scene)
                Text(UIStrings.n01.text(state.language)).font(JBType.subheadline)
            }
        case 7:
            VStack(alignment: .leading, spacing: Space.x2) {
                Text("Memory unlocked: Ah Ma's stall")
                    .font(JBType.headline)
                    .padding(Space.x3)
                    .background(JBColor.surfaceButter, in: RoundedRectangle(cornerRadius: Radius.md))
                Text(EnglishLines.byID["n01"]!.text.text(state.language)).font(JBType.subheadline)
            }
        case 8:
            VStack(alignment: .leading, spacing: Space.x2) {
                Text("In 2026, 21.4% of Singapore citizens were 65 or older.").font(JBType.caption)
                Text("Chinese dialects were the main home language for 8.7% of residents in 2020, down from 23.8% in 2000.").font(JBType.caption)
                Text("Jiak Ba? turns the words families need into a world to learn in and a Talk Board for real life.")
                    .font(JBType.subheadlineEmphasis)
                Button("Open Real Life Mode") { state.route = .realLife }
                    .buttonStyle(JBButtonStyle(variant: .secondary))
            }
        default:
            EmptyView()
        }
    }

    @ViewBuilder private var pinnedReplies: some View {
        switch beatIndex {
        case 4 where state.save.sealedPages.contains("pg_greeting"):
            HStack(spacing: Space.x2) {
                ResponseButton(state: state, responseID: "r01")
                ResponseButton(state: state, responseID: "r16")
            }
        case 6:
            HStack(spacing: Space.x2) {
                ResponseButton(state: state, responseID: "r02")
                ResponseButton(state: state, responseID: "r03")
            }
        default:
            EmptyView()
        }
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
            VStack(spacing: Space.x1) {
                Text(response.meaning.text(state.language)).font(JBType.headline)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(JBColor.accentInk)
        }
        .buttonStyle(JBButtonStyle(variant: .primary))
        .tint(JBColor.teal)
        .accessibilityLabel(response.meaning.text(state.language))
        .accessibilityHint("Plays a family recording if one is installed; otherwise a labelled placeholder sound")
    }
}

private struct ChapterOneView: View {
    @ObservedObject var state: GameState
    @State private var selected: Set<ConceptID> = []

    var body: some View {
        let index = min(state.save.chapterOneBeat, ChapterOne.beats.count - 1)
        let beat = ChapterOne.beats[index]
        VStack(alignment: .leading, spacing: Space.x3) {
            HStack { Text("CHAPTER 1").font(JBType.microEmphasis); Spacer(); Text("\(index + 1) / \(ChapterOne.beats.count)").font(JBType.caption) }
            Text(beat.title.text(state.language)).font(JBType.title)
            Text(beat.caption.text(state.language)).font(JBType.body).fixedSize(horizontal: false, vertical: true)
            if let id = beat.utteranceID, let utterance = Utterances.byID[id] { DialogueView(state: state, utterance: utterance) }
            chapterAction(index: index)
            if state.save.flags.contains("chapter1Complete") {
                Text("Daily Breakfast is ready. The corridor garden grows when you mark a real-life challenge done.")
                    .font(JBType.subheadlineEmphasis)
                Button("Open Daily Breakfast") {
                    state.requestedZone = .kitchen
                    state.open(.daily)
                }
                .buttonStyle(JBButtonStyle(variant: .primary))
            }
        }
        .padding(Space.x4)
        .foregroundStyle(JBColor.ink)
        .background(JBColor.surface, in: RoundedRectangle(cornerRadius: Radius.xl))
        .overlay(RoundedRectangle(cornerRadius: Radius.xl).stroke(JBColor.ink, lineWidth: 2))
        .frame(maxWidth: 920)
        .contentShape(RoundedRectangle(cornerRadius: Radius.xl))
        .onTapGesture { }
    }

    @ViewBuilder private func chapterAction(index: Int) -> some View {
        switch index {
        case 0:
            VStack(alignment: .leading, spacing: Space.x2) {
                Text(EnglishLines.byID["j02"]!.text.text(state.language)).font(JBType.caption)
                Text("Build: Kopi-O kosong peng").font(JBType.headline)
                HStack { orderCard(.coffee, "Kopi"); orderCard(.black, "O / black"); orderCard(.noSugar, "Kosong"); orderCard(.iced, "Peng") }
                Button("Place the order") {
                    state.save.selectedKopiOrder = selected
                    state.submitKopiOrder()
                    selected.removeAll()
                }.buttonStyle(JBButtonStyle(variant: .primary))
                Text("Kopi-O kosong peng: iced black coffee, no sugar.").font(JBType.caption)
            }
        case 1:
            Button("Leave a tissue packet to chope the table") { state.advanceChapter() }.buttonStyle(JBButtonStyle(variant: .primary))
        case 2:
            VStack(alignment: .leading, spacing: Space.x2) {
                if let rajan = Utterances.byID["u_c05"] { DialogueView(state: state, utterance: rajan) }
                Button("Mark shared words") {
                    state.markSharedWordLearned("w_makan")
                }.buttonStyle(JBButtonStyle(variant: .secondary))
                Button("Continue") { state.advanceChapter() }.buttonStyle(JBButtonStyle(variant: .primary))
            }
        case 3:
            VStack(alignment: .leading, spacing: Space.x2) {
                HStack {
                    Button("Validate: tell me about your stall") { state.chooseCare(.validate) }
                    Button("Redirect: let's have kopi") { state.chooseCare(.redirect) }
                    Button("Contradict") { state.chooseCare(.contradict) }
                }
                .buttonStyle(JBButtonStyle(variant: .secondary))
                if state.save.flags.contains("careContradicted"), let line = EnglishLines.byID["k01"] {
                    Text(line.text.text(state.language)).font(JBType.caption)
                }
            }
        case 4:
            VStack(alignment: .leading, spacing: Space.x2) {
                Text("Memory unlocked · Ah Ma's stall, 1968").font(JBType.headline)
                Text("The faces come back: customers around the kopitiam table, steam rising from the wok.")
                if state.save.flags.contains("careContradicted"), let line = EnglishLines.byID["k01"] {
                    Text(line.text.text(state.language)).font(JBType.caption)
                }
                Button("Add a family memory") { state.open(.memories) }.buttonStyle(JBButtonStyle(variant: .secondary))
                Button("Remember the stall") { state.advanceChapter() }.buttonStyle(JBButtonStyle(variant: .primary))
            }
        default:
            Button(index == ChapterOne.beats.count - 1 ? "Finish Chapter 1" : "Remember the stall") {
                state.advanceChapter()
            }
            .buttonStyle(JBButtonStyle(variant: .primary))
            if let hint = state.chapterHint { Text(hint).font(JBType.caption) }
        }
    }

    private func orderCard(_ concept: ConceptID, _ label: String) -> some View {
        Button {
            if selected.contains(concept) { selected.remove(concept) } else { selected.insert(concept) }
        } label: {
            Label(label, systemImage: selected.contains(concept) ? "checkmark.circle.fill" : "circle")
                .font(JBType.captionEmphasis)
                .padding(Space.x2)
                .foregroundStyle(JBColor.ink)
                .background(selected.contains(concept) ? JBColor.surfaceMint : JBColor.surfaceRaised, in: RoundedRectangle(cornerRadius: Radius.md))
        }
        .buttonStyle(JBButtonStyle(variant: .ghost))
        .accessibilityLabel("\(label), \(selected.contains(concept) ? "selected" : "not selected")")
    }
}
