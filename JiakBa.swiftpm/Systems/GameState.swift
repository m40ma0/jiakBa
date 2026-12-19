import Combine
import Foundation

@MainActor
final class GameState: ObservableObject {
    @Published var save: SaveGame { didSet { SaveStore.save(save) } }
    @Published var route: AppRoute = .title
    @Published var activePanel: GamePanel?
    @Published var selectedNeighbourID = "uncleLim"
    @Published var toast: String?
    @Published var soundCue: String?
    @Published var sealStampCount = 0
    @Published var journalPageID = "pg_greeting"
    @Published var journalSelectionWordID: String?
    @Published var journalHintWordID: String?
    @Published var journalAssignments: [String: ConceptID] = [:]
    @Published var clueCards: Set<ConceptID> = []
    @Published var playedResponseIDs: Set<String> = []
    @Published var sharedWordSeen = false
    @Published var earMessage: String?
    @Published var worldHour = WorldClock.currentHour
    @Published var weather: WeatherState = .clear
    @Published var showExplorePanel = false
    @Published var debugMenuVisible = false
    @Published var debugExploreOverride = false
    @Published var requestedZone: ZoneID?
    @Published var chapterHint: String?
    @Published var momentCaption: LText?
    @Published var momentLineID: String?
    @Published var momentGesture: Gesture?
    @Published var momentChoices: [ChoiceOption] = []
    @Published private(set) var debugDayOffset = 0

    init() {
        var loaded = SaveStore.load()
        if loaded.settings.lang == .my { loaded.settings.lang = .en }
        save = loaded
    }

    var language: Lang { save.settings.lang }
    var simulationDate: Date { Calendar.current.date(byAdding: .day, value: debugDayOffset, to: Date()) ?? Date() }
    private var localDayKey: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: simulationDate)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
    var prologueBeat: PrologueBeat { Prologue.beats[min(max(save.prologueBeat, 1), Prologue.beats.count - 1)] }
    var chapterBeat: ChapterBeat { ChapterOne.beats[min(save.chapterOneBeat, ChapterOne.beats.count - 1)] }
    var canAdvancePrologue: Bool {
        switch save.prologueBeat {
        case 4:
            return save.sealedPages.contains("pg_greeting")
                && (playedResponseIDs.contains("r01") || playedResponseIDs.contains("r16"))
                && save.words["w_makan"]?.level == .mastered
        case 6:
            return playedResponseIDs.contains("r02") && playedResponseIDs.contains("r03")
        default:
            return true
        }
    }

    func begin() {
        route = .game
        save.prologueBeat = max(save.prologueBeat, 1)
        save.checkpoint = "m_prologue:\(save.prologueBeat)"
    }

    func goTo(_ destination: AppRoute) { route = destination }

    func open(_ panel: GamePanel) { activePanel = panel }
    func openNeighbourStories(_ id: String) { selectedNeighbourID = id; activePanel = .neighbourStories }
    func markNeighbourStoryRead(_ id: String) { save.flags.insert("story_\(id)") }
    func closePanel() { activePanel = nil }

    func startPrologueOver() {
        save.prologueBeat = 1
        save.prologueCompleted = false
        save.checkpoint = "m_prologue:1"
        clueCards.removeAll()
        journalAssignments.removeAll()
        playedResponseIDs.removeAll()
    }

    func advancePrologue() {
        if save.prologueBeat < Prologue.beats.count - 1 {
            save.prologueBeat += 1
            save.checkpoint = "m_prologue:\(save.prologueBeat)"
        } else {
            save.prologueCompleted = true
            save.completedMoments.insert("m_prologue")
            save.chapter = max(save.chapter, 1)
            save.chapterOneBeat = 0
            save.checkpoint = "m_ch1:0"
        }
    }

    func collectClue(_ clue: Clue) {
        clueCards.insert(clue.concept)
        if clue.concept == .eat || clue.concept == .full {
            toast = clue.concept == .eat ? "Clue collected: EAT" : "Clue collected: FULL"
        }
        if clueCards.contains(.eat) && clueCards.contains(.full) {
            journalPageID = "pg_greeting"
            activePanel = .journal
        }
    }

    func selectJournalWord(_ id: String) { journalSelectionWordID = id }

    func placeJournalCard(_ concept: ConceptID) {
        guard let wordID = journalSelectionWordID else {
            toast = "Choose a word slot first."
            return
        }
        journalAssignments[wordID] = concept
        journalSelectionWordID = nil
    }

    func sealJournalPage() {
        guard let page = Pages.all.first(where: { $0.id == journalPageID }) else { return }
        let correct = page.wordIDs.allSatisfy { id in
            guard let word = Words.byID[id], let assigned = journalAssignments[id] else { return false }
            return word.concept == assigned
        }
        guard correct else {
            AudioDirector.shared.playWrongMatch()
            let attempts = (save.pageAttempts[page.id] ?? 0) + 1
            save.pageAttempts[page.id] = attempts
            if attempts >= 4 { toast = "Not quite. You can reveal the page now." }
            else if attempts >= 2 {
                let hintID = page.wordIDs.first(where: { id in
                    guard let expected = Words.byID[id]?.concept else { return false }
                    return journalAssignments[id] != expected
                })
                if let hintID, let expected = Words.byID[hintID]?.concept {
                    journalAssignments[hintID] = expected
                    journalHintWordID = hintID
                }
                toast = "A hint: one card is now in the right place."
            }
            else { toast = UIStrings.notQuite.text(language) }
            return
        }
        save.sealedPages.insert(page.id)
        journalHintWordID = nil
        for id in page.wordIDs {
            var progress = save.words[id] ?? WordProgress()
            progress.level = .sealed
            progress.box = max(progress.box, 1)
            save.words[id] = progress
        }
        activePanel = nil
        toast = nil
        sealStampCount += 1
        save.warmth += 1
        AudioDirector.shared.playSeal()
        AudioDirector.shared.playMusic(warmth: save.warmth, settings: save.settings)
    }

    func playResponse(_ id: String, rate: Float = 1) {
        guard let response = Responses.byID[id] else { return }
        playedResponseIDs.insert(id)
        for token in response.tokens {
            if case let .word(wordID) = token {
                var progress = save.words[wordID] ?? WordProgress()
                progress.used += 1
                if progress.level == .unknown { progress.level = .heard }
                save.words[wordID] = progress
            }
        }
        if id == "r01" || id == "r02" || id == "r03" { save.warmth += 1 }
        if response.tokens.contains(where: { token in
            if case let .word(wordID) = token { return Words.byID[wordID]?.sharedMalay != nil }
            return false
        }) {
            sharedWordSeen = true
        }
        let caption = response.meaning.text(language)
        switch VoiceBank.resolve(response.audioID ?? id, caption: caption) {
        case let .babble(_, fallbackCaption):
            toast = fallbackCaption
        case .recording:
            toast = save.settings.alwaysCaptions ? caption : nil
        }
        AudioDirector.shared.playFamilyLine(response.audioID ?? id, caption: caption, rate: rate)
        if (id == "r01" || id == "r16"), save.prologueBeat == 4, save.sealedPages.contains("pg_greeting") {
            markSharedWordLearned("w_makan", showToast: false)
            if let reply = Utterances.byID["u_p03"] {
                let replyCaption = reply.translation.text(language)
                let delay = AudioDirector.shared.duration(for: response.audioID ?? id, caption: caption) + 0.12
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(delay))
                    AudioDirector.shared.playFamilyLine(reply.audioID ?? reply.id, caption: replyCaption)
                }
            }
        }
    }

    func markEarUnavailable() {
        earMessage = UIStrings.modelMissing.text(language)
        toast = "No model or bundled recording is installed. No prediction was made."
    }

    func advanceChapter() {
        guard save.prologueCompleted else { return }
        if save.chapterOneBeat < ChapterOne.beats.count - 1 {
            save.chapterOneBeat += 1
            save.checkpoint = "m_ch1:\(save.chapterOneBeat)"
            save.warmth += 1
        } else {
            save.flags.insert("chapter1Complete")
            toast = "Chapter 1 complete. Daily Breakfast is unlocked."
        }
    }

    func submitKopiOrder() {
        let needed: Set<ConceptID> = [.coffee, .black, .noSugar, .iced]
        if save.selectedKopiOrder.isSuperset(of: needed) {
            save.selectedKopiOrder.removeAll()
            toast = "Ah Huat nods: Kopi-O kosong peng — ho!"
            advanceChapter()
        } else {
            save.orderTryCount += 1
            toast = save.orderTryCount.isMultiple(of: 2)
                ? "Ah Huat smiles: try the black, no-sugar, iced order."
                : "Not quite. No penalty—look at the coffee clues again."
        }
    }

    func revealCurrentPage() {
        guard let page = Pages.all.first(where: { $0.id == journalPageID }) else { return }
        for wordID in page.wordIDs {
            if let concept = Words.byID[wordID]?.concept { journalAssignments[wordID] = concept }
        }
        toast = "Here is one possible match."
        journalHintWordID = page.wordIDs.first
    }

    func chooseCare(_ style: CareStyle) {
        switch style {
        case .validate:
            save.warmth += 2
            save.flags.insert("careValidated")
        case .redirect:
            save.warmth += 1
            save.flags.insert("careRedirected")
        case .contradict:
            save.flags.insert("careContradicted")
            chapterHint = EnglishLines.byID["k01"]?.text.text(language)
        }
        advanceChapter()
    }

    func completeBreakfast() {
        let day = ISO8601DateFormatter().string(from: Calendar.current.startOfDay(for: simulationDate))
        if save.breakfast.lastDay != day {
            save.breakfast.streak += 1
            save.breakfast.total += 1
            save.breakfast.lastDay = day
        }
        toast = "Breakfast with Ah Ma: \(save.breakfast.streak)"
        activePanel = nil
    }

    func completeChallenge(_ id: String) {
        guard save.challengesDone.insert("\(id)_\(localDayKey)").inserted else { return }
        if save.garden.count < 5 { save.garden.append(Plant()) }
        else { save.garden[0].growth = min(save.garden[0].growth + 1, 4) }
        save.warmth += 1
    }

    func advanceDebugDay() {
        debugDayOffset += 1
        worldHour = 7
        weather = .clear
        toast = "Tomorrow morning. Breakfast reviews and challenges have moved to a new day."
    }

    func confirmEarPredictions(_ predictions: [EarPrediction]) {
        let labels = Set(predictions.filter { $0.source == "Family model" && $0.confidence >= 0.6 }.map(\.label))
        let confirmed = labels.sorted().compactMap { label in Words.all.first(where: { $0.earClass == label }) }
        guard !confirmed.isEmpty else {
            toast = "No family-model word at 60% confidence or higher to confirm."
            return
        }
        for word in confirmed { clueCards.insert(word.concept) }
        journalPageID = "pg_body"
        activePanel = .journal
        toast = "Added \(confirmed.count) model result card(s). Match and seal them in the Journal."
    }

    func challengeComplete(_ id: String) -> Bool {
        return save.challengesDone.contains("\(id)_\(localDayKey)")
    }

    func playStormSequence() {
        Task { @MainActor in
            weather = .cloudy
            try? await Task.sleep(for: .seconds(2))
            weather = .storm
            try? await Task.sleep(for: .seconds(6))
            weather = .clearing
            try? await Task.sleep(for: .seconds(4))
            weather = .clear
        }
    }

    func saveMemory(title: String, note: String, audioFilename: String? = nil, photoFilename: String? = nil) {
        save.memories.insert(MemoryRecord(title: title, note: note, audioFilename: audioFilename, photoFilename: photoFilename), at: 0)
    }

    func deleteMemory(_ memory: MemoryRecord) {
        save.memories.removeAll { $0.id == memory.id }
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Memories", isDirectory: true)
        for filename in [memory.audioFilename, memory.photoFilename].compactMap({ $0 }) {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(filename))
        }
    }

    func markSharedWordLearned(_ id: String, showToast: Bool = true) {
        guard let word = Words.byID[id], word.sharedMalay != nil else { return }
        var progress = save.words[id] ?? WordProgress()
        progress.level = .mastered
        save.words[id] = progress
        if showToast { toast = UIStrings.sharedWord.text(language) }
    }

    func hearDailyWord(_ id: String) {
        var progress = save.words[id] ?? WordProgress()
        progress.heard += 1
        if progress.level == .unknown { progress.level = .heard }
        if progress.nextDue == nil { progress.nextDue = simulationDate }
        save.words[id] = progress
        guard let word = Words.byID[id] else { return }
        AudioDirector.shared.playFamilyLine(word.wordAudioID ?? id, caption: word.gloss.text(language))
    }

    func markReviewCorrect(_ id: String) {
        var progress = save.words[id] ?? WordProgress()
        SpacedRepetition.markCorrect(&progress, today: simulationDate)
        save.words[id] = progress
    }

    func markReviewAgain(_ id: String) {
        var progress = save.words[id] ?? WordProgress()
        progress.box = 0
        progress.level = .heard
        progress.nextDue = Calendar.current.date(byAdding: .day, value: 1, to: simulationDate)
        save.words[id] = progress
        toast = "No problem. We'll practice this one again tomorrow."
    }

    func resetSave() {
        save = SaveGame()
        debugDayOffset = 0
        route = .title
        activePanel = nil
        requestedZone = nil
        journalPageID = "pg_greeting"
        journalSelectionWordID = nil
        journalHintWordID = nil
        journalAssignments.removeAll()
        clueCards.removeAll()
        playedResponseIDs.removeAll()
        sharedWordSeen = false
        earMessage = nil
        chapterHint = nil
    }
}
