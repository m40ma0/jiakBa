import Foundation

enum ConceptID: String, Codable, CaseIterable, Hashable, Sendable {
    case eat, full, notYet, come, me, you, here, thanks, goodKind, pain, leg, head, stomach
    case drink, water, sleep, toilet, medicine, cold, hot, scared, good, want, goHome, home
    case shop, whereQ, coffee, black, noSugar, iced, tasty, rain, already, people, lonely, happy, callFamily
}

enum WordCategory: String, Codable, Sendable {
    case greeting, body, needs, feelings, people, home, food, kopi, weather, grammar
}

struct Word: Identifiable, Codable, Sendable {
    let id: String
    let roman: String
    let poj: String?
    let hanzi: String?
    let gloss: LText
    let concept: ConceptID
    let category: WordCategory
    let wordAudioID: String?
    let earClass: String?
    let sharedMalay: String?
    let verified: Bool
}

enum SpeakerID: String, Codable, Sendable {
    case ahma, siti, jun, uncleLim, ahHuat, rajan, kakWati, narrator
}

enum Token: Codable, Hashable, Sendable {
    case word(String)
    case particle(String)
    case text(String)
}

enum Gesture: String, Codable, Sendable {
    case patBelly, mimeEat, mimeDrink, rubKnee, beckon, pointPhoto, holdHand, laugh, worriedLook, nod, wave
}

struct Utterance: Identifiable, Codable, Sendable {
    let id: String
    let speaker: SpeakerID
    let tokens: [Token]
    let translation: LText
    let audioID: String?
    let gesture: Gesture?
    let verified: Bool
}

struct JournalPage: Identifiable, Codable, Sendable {
    let id: String
    let title: LText
    let wordIDs: [String]
    let preRevealed: [String]
    let decoys: [ConceptID]
}

struct Response: Identifiable, Codable, Sendable {
    let id: String
    let tokens: [Token]
    let meaning: LText
    let audioID: String?
    let concepts: [ConceptID]
    let verified: Bool
}

struct Clue: Identifiable, Codable, Sendable {
    let id: String
    let label: LText
    let concept: ConceptID
}

enum KnowledgeLevel: Int, Codable, Sendable { case unknown, heard, sealed, practiced, mastered }
enum CareStyle: String, Codable, Sendable { case validate, redirect, contradict }

struct ChoiceOption: Sendable {
    let label: LText
    let style: CareStyle
    let responseID: String?
    let setsFlag: String
}

struct WordProgress: Codable, Sendable {
    var level: KnowledgeLevel = .unknown
    var box: Int = 0
    var nextDue: Date?
    var heard = 0
    var used = 0
}

struct MemoryRecord: Identifiable, Codable, Equatable, Sendable {
    var id: UUID = UUID()
    var title: String
    var note: String
    var audioFilename: String?
    var photoFilename: String?
    var createdAt: Date = Date()
}

struct BreakfastState: Codable, Sendable {
    var lastDay: String?
    var streak = 0
    var total = 0
}

struct Plant: Identifiable, Codable, Equatable, Sendable {
    var id: UUID = UUID()
    var growth = 0
}

struct AppSettings: Codable, Sendable, Equatable {
    var lang: Lang = .en
    var readAloud = true
    var textScale = 1.0
    var highContrast = false
    var reduceMotionOverride = false
    var showHanzi = false
    var showPOJ = false
    var alwaysCaptions = true
    var soundCues = true
    var realTimeClock = true
    var masterVolume = 0.8
    var musicVolume = 0.35
    var voiceVolume = 1.0
    var ambienceVolume = 0.35

    private enum CodingKeys: String, CodingKey {
        case lang, readAloud, textScale, highContrast, reduceMotionOverride, showHanzi, showPOJ
        case alwaysCaptions, soundCues, realTimeClock, masterVolume, musicVolume, voiceVolume, ambienceVolume
    }

    init() { }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        lang = try values.decodeIfPresent(Lang.self, forKey: .lang) ?? .en
        readAloud = try values.decodeIfPresent(Bool.self, forKey: .readAloud) ?? true
        textScale = try values.decodeIfPresent(Double.self, forKey: .textScale) ?? 1
        highContrast = try values.decodeIfPresent(Bool.self, forKey: .highContrast) ?? false
        reduceMotionOverride = try values.decodeIfPresent(Bool.self, forKey: .reduceMotionOverride) ?? false
        showHanzi = try values.decodeIfPresent(Bool.self, forKey: .showHanzi) ?? false
        showPOJ = try values.decodeIfPresent(Bool.self, forKey: .showPOJ) ?? false
        alwaysCaptions = try values.decodeIfPresent(Bool.self, forKey: .alwaysCaptions) ?? true
        soundCues = try values.decodeIfPresent(Bool.self, forKey: .soundCues) ?? true
        realTimeClock = try values.decodeIfPresent(Bool.self, forKey: .realTimeClock) ?? true
        masterVolume = try values.decodeIfPresent(Double.self, forKey: .masterVolume) ?? 0.8
        musicVolume = try values.decodeIfPresent(Double.self, forKey: .musicVolume) ?? 0.35
        voiceVolume = try values.decodeIfPresent(Double.self, forKey: .voiceVolume) ?? 1
        ambienceVolume = try values.decodeIfPresent(Double.self, forKey: .ambienceVolume) ?? 0.35
    }
}

struct SaveGame: Codable, Sendable {
    var version = 1
    var words: [String: WordProgress] = [:]
    var sealedPages: Set<String> = []
    var completedMoments: Set<String> = []
    var flags: Set<String> = []
    var checkpoint: String?
    var chapter = 0
    var warmth = 0
    var breakfast = BreakfastState()
    var garden: [Plant] = []
    var challengesDone: Set<String> = []
    var memories: [MemoryRecord] = []
    var favoriteResponseIDs: Set<String> = []
    var favoriteConcepts: Set<ConceptID> = []
    var pageAttempts: [String: Int] = [:]
    var settings = AppSettings()
    var prologueBeat = 0
    var prologueCompleted = false
    var chapterOneBeat = 0
    var selectedKopiOrder: Set<ConceptID> = []
    var orderTryCount = 0

    private enum CodingKeys: String, CodingKey {
        case version, words, sealedPages, completedMoments, flags, checkpoint, chapter, warmth, breakfast
        case garden, challengesDone, memories, favoriteResponseIDs, favoriteConcepts, pageAttempts, settings, prologueBeat, prologueCompleted
        case chapterOneBeat, selectedKopiOrder, orderTryCount
    }

    init() { }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        version = try values.decodeIfPresent(Int.self, forKey: .version) ?? 1
        words = try values.decodeIfPresent([String: WordProgress].self, forKey: .words) ?? [:]
        sealedPages = try values.decodeIfPresent(Set<String>.self, forKey: .sealedPages) ?? []
        completedMoments = try values.decodeIfPresent(Set<String>.self, forKey: .completedMoments) ?? []
        flags = try values.decodeIfPresent(Set<String>.self, forKey: .flags) ?? []
        checkpoint = try values.decodeIfPresent(String.self, forKey: .checkpoint)
        chapter = try values.decodeIfPresent(Int.self, forKey: .chapter) ?? 0
        warmth = try values.decodeIfPresent(Int.self, forKey: .warmth) ?? 0
        breakfast = try values.decodeIfPresent(BreakfastState.self, forKey: .breakfast) ?? BreakfastState()
        garden = try values.decodeIfPresent([Plant].self, forKey: .garden) ?? []
        challengesDone = try values.decodeIfPresent(Set<String>.self, forKey: .challengesDone) ?? []
        memories = try values.decodeIfPresent([MemoryRecord].self, forKey: .memories) ?? []
        favoriteResponseIDs = try values.decodeIfPresent(Set<String>.self, forKey: .favoriteResponseIDs) ?? []
        favoriteConcepts = try values.decodeIfPresent(Set<ConceptID>.self, forKey: .favoriteConcepts) ?? []
        pageAttempts = try values.decodeIfPresent([String: Int].self, forKey: .pageAttempts) ?? [:]
        settings = try values.decodeIfPresent(AppSettings.self, forKey: .settings) ?? AppSettings()
        prologueBeat = try values.decodeIfPresent(Int.self, forKey: .prologueBeat) ?? 0
        prologueCompleted = try values.decodeIfPresent(Bool.self, forKey: .prologueCompleted) ?? false
        chapterOneBeat = try values.decodeIfPresent(Int.self, forKey: .chapterOneBeat) ?? 0
        selectedKopiOrder = try values.decodeIfPresent(Set<ConceptID>.self, forKey: .selectedKopiOrder) ?? []
        orderTryCount = try values.decodeIfPresent(Int.self, forKey: .orderTryCount) ?? 0
    }
}

enum AppRoute: String, Codable { case title, game, realLife, settings, about, designGallery }
enum ZoneID: String, Codable, CaseIterable, Hashable, Sendable { case busStop, walkway, voidDeck, liftL1, liftL7, corridor, kitchen, livingRoom, bedroom, kopitiam }

extension ZoneID {
    var displayName: String {
        switch self {
        case .busStop: "Bus stop"
        case .walkway: "Covered walkway"
        case .voidDeck: "Void deck"
        case .liftL1: "Lift · Level 1"
        case .liftL7: "Lift · Level 7"
        case .corridor: "Ah Ma's corridor"
        case .kitchen: "Kitchen"
        case .livingRoom: "Living room"
        case .bedroom: "Bedroom"
        case .kopitiam: "Kopitiam"
        }
    }
}

enum GamePanel: String, Identifiable {
    case journal, talkBoard, ear, phone, memories, voiceStudio, daily, help, neighbourStories
    var id: String { rawValue }
}
