# Jiak Ba? — Technical Spec

The app has a SwiftUI shell, a SpriteKit world and SwiftUI overlays. `GameState` is the single source of truth. Everything is offline.

## 1. Project setup (Swift Playground 4.7)
**Step 0 (done by the human; see BUILD_PLAN):** In Swift Playground, create a new **App** named `JiakBa`. Save or move it to `<repo>/JiakBa.swiftpm`, run it once (blank app), and close it.

Resource lookup goes through `ResourceLocator`: Swift Playground puts processed resources in the main app bundle, while Xcode may put them in a nested resource bundle. Do not rely on a generated SwiftPM resource bundle in Playground builds.

Edits Claude may make to `Package.swift`, and only these:
1. Add `resources: [.process("Resources")]` to the existing `executableTarget`, and create `Resources/` with a placeholder file so the folder is never empty.
2. Add the microphone capability. **Preferred:** the human adds it in Swift Playground (App Settings → Capabilities → Microphone). **Fallback:** add it to the `.iOSApplication(...)` product:
   `capabilities: [.microphone(purposeString: "Jiak Ba? listens only when you press Listen or Record. Audio never leaves this device.")]`
3. Set `supportedInterfaceOrientations` to `[.landscapeRight, .landscapeLeft]`. Leave `supportedDeviceFamilies` as `[.pad, .phone]`.

Leave everything else exactly as Swift Playground generated it: tools version, `AppleProductTypes` import, team ID, bundle ID, target name and `path: "."`. If the human's Swift Playground can't open the package after an edit, revert it and ask the human to make the change through the Swift Playground UI.

## 2. Files (target ≈ 60 files, each under 400 lines)
```
App/       JiakBaApp.swift  RootView.swift  TitleView.swift  LanguagePicker.swift  AboutView.swift
Game/      WorldScene.swift  Layers.swift  WorldBuilder.swift  Segments.swift  Pathfinder.swift
           CharacterNode.swift  CharacterLook.swift  NPCDirector.swift  Interactables.swift
           CameraRig.swift  LightingSystem.swift  WeatherSystem.swift  Vignettes.swift
           ArtFactory.swift  ArtPrimitives.swift  ArtKeys.swift  MomentDirector.swift  SceneHolder.swift
UI/        GameScreen.swift  HUDView.swift  DialogueView.swift  TokenView.swift  FlowLayout.swift
           JournalView.swift  CardView.swift  SealAnimation.swift  TalkBoardView.swift  EarView.swift
           PhoneView.swift  ExplorePanel.swift  CaptionView.swift  HintToast.swift  ChoiceView.swift
           EndCardView.swift  SoundCueOverlay.swift  MemoryWallView.swift  VoiceStudioView.swift
           RealLifeView.swift  SettingsView.swift  DebugMenu.swift
Systems/   GameState.swift  SaveStore.swift  AudioDirector.swift  SoundSynth.swift  MusicDirector.swift
           VoiceBank.swift  EarService.swift  ModelStore.swift  RecorderService.swift  L10n.swift
           ResourceLocator.swift  Haptics.swift  WorldClock.swift  SpacedRepetition.swift  Tuning.swift
           SelfTest.swift  Optional/HandoverNote.swift
Model/     LText.swift  Word.swift  Utterance.swift  JournalPage.swift  Response.swift  Moment.swift
           Progress.swift  SaveGame.swift  VoicePack.swift  MemoryRecord.swift  IDs.swift
Content/   Words.swift  Utterances.swift  Pages.swift  Responses.swift  Moments_Prologue.swift
           Moments_Ch1.swift  Moments_Daily.swift  Strings_UI.swift  CareTips.swift  Stats.swift  Clues.swift
Resources/ Voices/*.m4a  SFX/*(optional)  Models/AhMaEar.mlmodelbin  Art/(optional PNG overrides)
```

## 3. State and data flow
- `@MainActor final class GameState: ObservableObject` holds:
  - `save: SaveGame`, `route: Route`, `zone: ZoneID`
  - `dialogue: DialoguePresentation?`, `journal: JournalSession?`, `talkBoard: TalkBoardSession?`, `ear: EarSession?`, `choice: ChoiceSession?`
  - `caption: LText?`, `hint: LText?`, `endCard: EndCard?`, `soundCues: [SoundCue]`, `trayCards: [ConceptID]`
  - `settings: Settings`, `isMomentRunning: Bool`
- The scene and the UI communicate only through **intents**: `state.send(.tapWorld(CGPoint))`, `.tapInteractable(id)`, `.dialogueAdvance`, `.journalSeal`, `.talkBoardPlay([ResponseID])`, and so on.
- `WorldScene` holds a reference to `GameState` and a `MomentDirector`. On each frame it reads only what it needs (player target, time, weather). It never mutates progress directly.
- `MomentDirector` (@MainActor) runs `MomentStep`s with `async`/`await`. Steps that need the player resolve through `CheckedContinuation`s that `GameState` resumes, e.g. when the player seals a page. After each completed step it saves a checkpoint (`momentID`, `stepIndex`) so the app resumes mid-moment.
- `SceneHolder: ObservableObject` creates the `WorldScene` **once**. `GameScreen` uses `@StateObject var holder` and `SpriteView(scene: holder.scene, options: [.ignoresSiblingOrder])`. This avoids SwiftUI re-creating the scene, a common bug.

## 4. Models (Foundation only, all `Sendable`)
```swift
enum Lang: String, Codable, CaseIterable, Sendable { case en, id, fil, my }   // my = Burmese

struct LText: Codable, Hashable, Sendable {
    var en: String; var id: String? = nil; var fil: String? = nil; var my: String? = nil
    var verified: Set<Lang> = [.en]                 // never add a language here in code you generate
    func text(_ l: Lang) -> String { /* fall back to en if missing */ }
}

enum ConceptID: String, Codable, Sendable, CaseIterable {   // pictogram ids (drawn in ArtFactory)
    case eat, full, notYet, come, me, you, here, thanks, goodKind, pain, leg, head, stomach,
         drink, water, sleep, toilet, medicine, cold, hot, scared, good, want, goHome, home,
         shop, whereQ, coffee, black, noSugar, iced, tasty, rain, already, people, lonely, happy, callFamily
}
enum WordCategory: String, Codable, Sendable { case greeting, body, needs, feelings, people, home, food, kopi, weather, grammar }

struct Word: Identifiable, Codable, Sendable {
    let id: String                 // "w_jiak"
    let roman: String              // everyday Singapore romanisation, e.g. "jiak"
    let poj: String?               // Pe̍h-ōe-jī, e.g. "chia̍h"
    let hanzi: String?             // "食"
    let gloss: LText               // short meaning, e.g. EAT
    let concept: ConceptID
    let category: WordCategory
    let wordAudioID: String?       // isolated-word clip, e.g. "ahma_w_jiak"
    let earClass: String?          // classifier label, e.g. "tia"
    let sharedMalay: String?       // e.g. "makan" → instantly understood
    let verified: Bool
}

enum SpeakerID: String, Codable, Sendable { case ahma, siti, jun, uncleLim, ahHuat, rajan, kakWati, narrator }
enum Token: Codable, Hashable, Sendable { case word(String), particle(String), text(String) }  // text = names, punctuation, Malay

struct Utterance: Identifiable, Codable, Sendable {
    let id: String                 // "u_p02"
    let speaker: SpeakerID
    let tokens: [Token]
    let translation: LText         // natural sentence, shown when all words are known
    let audioID: String?           // "ahma_u_p02"
    let gesture: Gesture?
    let verified: Bool
}
enum Gesture: String, Codable, Sendable { case patBelly, mimeEat, mimeDrink, rubKnee, beckon, pointPhoto, holdHand, laugh, worriedLook, nod, wave }

struct JournalPage: Identifiable, Codable, Sendable {
    let id: String; let title: LText; let wordIDs: [String]
    let preRevealed: [String]      // e.g. "w_buay" in the Prologue
    let decoys: [ConceptID]
}
struct Response: Identifiable, Codable, Sendable {      // Talk Board phrases
    let id: String; let tokens: [Token]; let meaning: LText; let audioID: String?   // "fam_r01"
    let concepts: [ConceptID]; let verified: Bool
}

enum KnowledgeLevel: Int, Codable, Sendable { case unknown, heard, sealed, practiced, mastered }
struct WordProgress: Codable, Sendable {
    var level: KnowledgeLevel = .unknown
    var box = 0; var nextDue: Date? = nil; var heard = 0; var used = 0
}
```
`SaveGame` holds: `version`, `words: [String: WordProgress]`, `sealedPages`, `completedMoments`, `flags`, `checkpoint`, `chapter`, `warmth`, `breakfast` (lastDay, streak, total), `garden: [Plant]`, `challengesDone`, `memories: [MemoryRecord]`, `activeVoicePack`, `character: CharacterChoice`, `settings`.

`Settings` holds: `lang`, `readAloud`, `textScale`, `highContrast`, `reduceMotionOverride`, `showHanzi`, `showPOJ`, `alwaysCaptions`, `soundCues`, `realTimeClock`, and the `master`/`music`/`voice`/`ambience` volumes.

## 5. Moment scripting
```swift
enum MomentStep: Sendable {
    case caption(LText)                          // full-width narration card; tap to continue
    case hint(LText)                             // toast; doesn't block
    case say(String)                             // utterance ID → dialogue + audio + gesture; waits for tap
    case sayPlain(SpeakerID, LText, audioID: String?)   // English lines (Jun) with subtitles
    case gesture(SpeakerID, Gesture)
    case walkNPC(SpeakerID, to: String)          // marker ID
    case waitPlayerAt(String, hint: LText)       // waits until the player reaches the marker or interactable
    case clues([String])                         // clue IDs to glow; waits until all are tapped
    case journal(String)                         // page ID; waits for the seal
    case talkBoard(offer: [String], expect: [String]?)   // response IDs; waits for play
    case ear(clipID: String, page: String?)      // runs the real EarService; waits for confirm
    case choice([ChoiceOption])                  // care choice → branches by flag
    case warmth(Int)
    case camera(CameraShot)                      // .follow, .focus(id, zoom), .liftRide(from:to:)
    case time(hour: Double, over: Double)
    case weather(WeatherState)
    case sfx(String), music(MusicCue)
    case memory(String)                          // flashback + unlock frame
    case fade(out: Double, hold: Double, in: Double)
    case wait(Double)
    case endCard(EndCard)
    case setFlag(String)
    case branch(flag: String, then: [MomentStep], else: [MomentStep])
}
struct ChoiceOption: Sendable { let label: LText; let style: CareStyle; let responseID: String?; let setsFlag: String }
enum CareStyle: String, Sendable { case validate, redirect, contradict }
struct Moment: Sendable { let id: String; let zone: ZoneID; let trigger: MomentTrigger; let steps: [MomentStep] }
enum MomentTrigger: Sendable { case onStart, enterZone(ZoneID), interact(String), daily, after(String) }
```
The Prologue is a single moment `m_prologue`, written in `Moments_Prologue.swift` straight from GAME_DESIGN §7.

## 6. World engine (SpriteKit)
- **Scale:** `scaleMode = .resizeFill`. The camera scales so the visible world is **720 units tall** whatever the device. The world is about 6000 × 2400 units: the street is at y = 0 and the block runs to L12 at about 2300.
- **Layers (z order and parallax factor):**
  | Layer | z | Parallax |
  |---|---|---|
  | sky | −100 | 0 |
  | farBlocks | −80 | 0.15 |
  | midTrees | −60 | 0.4 |
  | backWalls | −40 | 0.9 |
  | main (floors, props, characters) | 0 | 1.0 |
  | foreground (plants, railings) | 40 | 1.15 |
  | weather | 60 | camera-attached |
  | lightTint | 80 | camera-attached multiply overlay |
  | hints | 90 | — |

  Parallax is applied in `didSimulatePhysics` from the camera's x.
- **Navigation:** `struct Segment { id, zone, y, minX, maxX, surface, indoor, label }` and `struct Portal { id, a: (segment, x), b: (segment, x), kind: .door/.gate/.lift/.ramp, transition }`. `Pathfinder` runs BFS over segments, and the result is a queue of walk-to-x steps and portal traversals.
  - A tap picks the tapped interactable's segment, or else the nearest segment within ±60 units vertically.
  - A lift portal triggers the cinematic **lift ride**: the camera tracks the lift car through the floors over 6 s (1.5 s on repeat rides, skippable).
- **CharacterNode:** a parts hierarchy (see GAME_DESIGN §12). It exposes `walk(toX:)`, `face(_:)`, `play(_ gesture:)`, `setTalking(level:)`. It emits footstep events at leg-phase crossings. Walking speed comes from `Tuning.walkSpeed` (110 u/s).
- **NPCDirector:** schedules driven by `WorldClock` (hour → marker and activity). It runs idle loops for chess moves, taichi poses and the wok toss (with flame particles), and ambient barks (babble plus an icon bubble) every 20–40 s while the player is nearby.
- **Vignettes:** cheap looping micro-scenes in the neighbours' units (2–4 sprites each). They're visible during the lift ride and through lit windows at night.
- **Interactables:** `id`, `node`, `label: LText`, `interactX`, `kind` (`.npc`, `.object`, `.clue`, `.door`), `enabled`. Each one also registers with the Explore panel.
- **CameraRig:** a critically damped spring (ω = 4) with 80 u look-ahead and per-zone clamps. `shot(.focus(id), zoom: 1.35)` frames conversations. With Reduce Motion it cuts.
- **Performance budget:**
  - ≤ 400 visible nodes, with `shouldCullNonVisibleNodes = true`.
  - Textures are cached and no `SKShapeNode` is used in steady state.
  - Emitters are capped (rain ≤ 400 per second).
  - 60 fps on a 2020+ iPad, ≥ 30 fps in the Simulator.
  - The debug menu shows FPS and the node count.

## 7. ArtFactory: art drawn in code
- `@MainActor final class ArtFactory`, with `func texture(_ key: ArtKey) -> SKTexture`. It draws with `UIGraphicsImageRenderer` at screen scale, then caches the result. `prewarm(_ keys:)` runs in chunks across frames while the title screen is showing; the title must appear in under 2 s.
- **Primitives** (`ArtPrimitives.swift`):
  - basics: ink rounded rects and paths with a 2 px outline; a one-tone shadow; tiled paper grain (generated once as noise, at 6% opacity)
  - building parts: window grid, metal gate grille, railing, kopitiam tiles, terrazzo
  - props: laundry (shirt shapes in random palette colours), rain tree canopy, clouds, steam wisp, kopi cup, rice bowl, chess board, ceiling fan, altar, rattan chair, TV, lantern, potted plants (5 growth stages)
  - text: stall signboards drawn with Core Text (e.g. "亞發咖啡 Ah Huat Kopi"), and the **chop seal**: a red rounded square with the word's Hanzi in white, roughened edges
  - **pictograms** for every `ConceptID`: simple, bold, readable at 44 pt, with consistent stroke weight
- **Characters:** `CharacterLook` (skin, hair style and colour, outfit colours, accessories such as a hijab, walking stick or glasses) feeds `ArtFactory`, which produces the part textures.
- **Override hook:** if `ResourceLocator` finds `art_<key>.png`, use it instead, so hand-drawn art can be dropped in later.
- **Memory flashbacks** reuse the same textures through an `SKEffectNode` with a sepia `CIFilter` (CISepiaTone plus a vignette) and a slight blur at the edges.

## 8. SwiftUI overlays
- `GameScreen` is a `ZStack`: the SpriteView, then `HUDView` (lantern, phone button, Explore button when VoiceOver is on), dialogue, journal, Talk Board, Ear, choices, captions, toasts, sound cues and the end card. Overlays animate with `.spring`, or cross-fade under Reduce Motion.
- **DialogueView / TokenView:** speaker name and portrait, then tokens in `FlowLayout` (a custom `Layout`).
  - A known token shows `gloss` (bold, `.title3`) with `roman` above it (`.caption`), plus Hanzi if `showHanzi` is on.
  - An unknown token shows `roman` with `.blur(radius: 2.5)` and a wavy underline. Tapping it plays `wordAudioID` and shows "Not deciphered yet".
  - The translation row appears when every word is known.
  - Buttons: Replay, Slow (rate 0.75 via `AVAudioUnitTimePitch`), and Read aloud (the translation, in the player's language).
  - Accessibility label example: "Ah Ma says: eat, full, unknown word b-u-a-y. Double-tap to replay."
- **JournalView:** a red notebook spread. Word slots sit on the left (roman, a play button, Hanzi if enabled) and the card tray on the right. Drag and drop uses `.draggable`/`.dropDestination`, and there's a tap-tap alternative. The **Seal** button plays `SealAnimation` (stamp scale 1.6 → 1.0, a dust-particle ring, haptic) followed by `AudioDirector.sfx("seal")`.
- **TalkBoardView:** a grid of `CardView`s at ≥ 88 pt. A compose strip holds up to 3 cards. Play goes through `VoiceBank`, and a voice badge shows who recorded it. In Real Life Mode it gains the "Flip to Ah Ma" two-sided layout.
- **EarView:**
  - Shows the clip's waveform (downsampled from its samples) and animates the analysis windows as results arrive.
  - Lists the top 3 per window and an aggregate, with **numeric confidences**, plus a built-in classifier row (cough, crying, laughter, speech).
  - States: idle, analysing, result, unsure, model-missing, mic-denied.
- **PhoneView:** Siti's phone, which slides up. Apps: Journal, Talk Board, Ear, Messages (Jun, Kak Wati, and Siti's family at home), Map (Go to…), Settings.
- **ExplorePanel** (shown automatically when VoiceOver or Switch Control is running, and optional otherwise): "Nearby" (interactables sorted by distance) and "Go to" (destinations). Each is a button that sends an intent.
- **SoundCueOverlay:** an edge ripple with an icon, a label and a direction for each audible event, when `soundCues` is on.
- Text uses Dynamic Type styles throughout, multiplied by `textScale`, and avoids fixed heights.

## 9. Audio
- **One `AVAudioEngine`:**
  - `ambienceBus` (two `AVAudioPlayerNode`s that cross-fade, for zone beds)
  - `weatherBus` (rain loop plus thunder pool)
  - `sfxBus` (a pool of 8 players)
  - `voiceBus` (a player feeding `AVAudioUnitTimePitch`)
  - `musicBus` (a pool of 6 players)
  - Each bus goes through its own `AVAudioMixerNode` into the main mixer. An `AVAudioUnitEQ` low-pass on ambience and weather is enabled when indoors (cutoff 800 Hz, 0.4 s ramp).
- **Session:** `.playback` (plays with the silent switch on). Use `.playAndRecord` with `.defaultToSpeaker` only while recording or listening live, then restore. Handle interruptions and route changes.
- **SoundSynth:** pure functions that return mono 44.1 kHz Float32 `AVAudioPCMBuffer`s, rendered in a `Task.detached` at launch and cached. Loops are made seamless with a 200 ms cross-fade.
  | Sound | Recipe |
  |---|---|
  | Rain | Pink noise → one-pole LP 2.5 kHz → slow amplitude LFO 0.07 Hz; 12 s loop |
  | Thunder | Brown noise, 40 ms attack, 3–5 s exponential decay, LP 300 Hz, a crackle burst at the start |
  | Insects | 4.8–6 kHz sine, 40 Hz AM, random 0.3–1.2 s bursts |
  | Koel | Two-note "ko-el" with a 600→900 Hz glide, 2nd and 3rd harmonics at −12 dB. Each repeat is 3% higher, ×5–8 repeats |
  | Lift ding | 1318 Hz + 1760 Hz partials plus an inharmonic 2637 Hz at −18 dB, 1.2 s decay |
  | Fan | 72 Hz hum plus low noise, −30 dB |
  | Kopitiam | Band-passed noise 300–3 kHz with random syllable-rate AM; cup clinks (3.1 and 5.3 kHz, 80 ms decay); wok bursts (noise with an LP sweep) |
  | Footsteps | Filtered noise ticks per surface (tile: bright, 25 ms; concrete: 1.5 kHz, 35 ms; wet: plus a splash noise tail) |
  | Seal "thunk" | 90 Hz sine thump plus a band-passed wood knock at 700 Hz |
  | Music | Karplus–Strong plucks on D pentatonic (D E F♯ A B, 2 octaves), phrases of 4–8 notes every 6–12 s. Warmth > 3 adds a sustained sine pad |
  | Babble | Per syllable, 70–120 ms of 3 weighted harmonics shaped like a vowel, with a pitch glide from a small Hokkien-like tone-contour table. Base pitch: Ah Ma 210 Hz, Siti 250 Hz, Jun 140 Hz, uncles 115 Hz |
- **VoiceBank.resolve(lineID):** the argument is an `audioID` such as `ahma_u_p02` or `fam_r02`. Try the active family pack first (`Documents/VoicePacks/<pack>/<audioID>.m4a`), then the bundled `Resources/Voices/<audioID>.m4a`, then babble with a mandatory caption. **Lip flap:** a tap on the voice mixer computes RMS at 30 Hz and hops to the main actor with the level value.
- **Mix:** voices at 0 dB, ambience −14 dB ducking a further −6 dB during dialogue, music −20 dB.

## 10. Ear: on-device listening
- **ModelStore.loadEar() async throws -> MLModel:**
  1. Return the cached compiled model from Application Support if one exists.
  2. Otherwise find `AhMaEar.mlmodelbin` through ResourceLocator, copy it to tmp as `AhMaEar.mlmodel`, and call `MLModel.compileModel(at:)`.
  3. Move the result into the cache and load it.
  - It can throw `.notInstalled`.
- **File analysis** (the Prologue and demo clips): in a `Task.detached`, create `SNAudioFileAnalyzer(url:)` and add two requests:
  - `SNClassifySoundRequest(mlModel:)` with a 1.0 s window and 50% overlap
  - `SNClassifySoundRequest(classifierIdentifier: .version1)` (Apple's built-in sounds)
  - Results go to a lock-protected observer and come back as `[EarWindow]` (time, top-3 label/confidence pairs). Then hop to the main actor.
- **Live:** an `AVAudioEngine` input tap feeds `SNAudioStreamAnalyzer`. A label is accepted only when it is top-1 for 2 consecutive windows at ≥ 0.6; otherwise the state is "unsure" and the top-3 cards are shown. Request the mic only from an explicit **Listen live** or **Record** button, after a one-screen explanation (`AVAudioApplication.requestRecordPermission`).
- **Labels:** `tia, kha, jiak, lim_zui, pang_jio, khun, tng_chu, background`. They map to word IDs through `Word.earClass`.
- **Training** (macOS, `tools/`, outside the package):
  - `tools/slice.swift`: cuts long recordings in `data/ear/raw/<class>/` into 1.0 s clips at energy peaks. Background audio is cut on a sliding window.
  - `tools/augment.swift`: for each training clip, writes noise-mixed versions (using files in `data/ear/noise/`), ±100 cents pitch, 0.9×/1.1× speed and ±4 dB gain into `data/ear/train_aug/`.
  - `tools/train_ear.swift`: `import CreateML`. Trains `MLSoundClassifier(trainingData: .labeledDirectories(at: train_aug))`, evaluates on `data/ear/test` (**held-out speakers where possible**), and prints per-class precision and recall plus the confusion matrix to `tools/ear_metrics.json`. Writes the model with metadata, then copies it to `JiakBa.swiftpm/Resources/Models/AhMaEar.mlmodelbin`.
  - Run with `swift tools/train_ear.swift` on a Mac with Xcode. Report real accuracy in PROGRESS.md and in the About screen.

## 11. Recording, voice packs and memories
- **RecorderService:** `AVAudioRecorder`, AAC, 44.1 kHz, mono, 64 kbps. Includes a live level meter, a 30 s cap per line, trimming of silence at both ends, and normalisation to about −16 LUFS when exported.
- **Packs** are stored at `Documents/VoicePacks/<packID>/manifest.json` (name, speaker, relationship, consent noted, date) plus `<lineID>.m4a`. One pack is active for Family (Hokkien) and one for Helper (own language).
- **Memories** are stored at `Documents/Memories/<uuid>.json` plus `.m4a` plus an optional `.jpg` (via `PhotosPicker`). They show on the Memory Wall in both the game and Real Life Mode.
- **Export:** a `ShareLink` with the folder contents zipped (stretch).

## 12. Build, run and verify
```bash
# from the repo root
tools/content_check.sh                         # swiftc-compiles Model+Content+tools/ContentCheck.swift and runs it
cd JiakBa.swiftpm && xcodebuild -list          # discover the scheme name
xcodebuild -scheme "<Scheme>" -destination 'generic/platform=iOS Simulator' -derivedDataPath ../build build
xcrun simctl list devices available | grep -i ipad
xcrun simctl boot "<an available iPad>" ; open -a Simulator
APP=$(find ../build -path "*iphonesimulator*" -name "*.app" | head -1)
xcrun simctl install booted "$APP"
xcrun simctl launch booted "<bundleIdentifier from Package.swift>"
sleep 6 && xcrun simctl io booted screenshot ../shots/phaseN.png
```
If `xcodebuild` can't build the `.swiftpm` directly, try opening it once in Xcode. If that fails too, say so and fall back to the human testing in Swift Playground.

**`ContentCheck.swift` checks:**
- IDs are unique.
- Every token, page, response, clue and moment reference resolves.
- Every `LText` has English.
- It lists the unverified strings for each language and the unverified Hokkien.
- It lists required audio IDs that are missing from `Resources/Voices` (Prologue first).
- It checks that the Prologue's estimated reading time is ≤ 2:40, counting lines at 180 wpm plus fixed beat durations.

**DebugMenu** (5 taps on the title logo; all of it must be removable for submission with a `Tuning.debugEnabled = false` flag):
- jump to any moment or step
- set the hour, set the weather
- grant or reset words, reset the save
- toggle the "no model" and "no mic" simulations
- show FPS and node count
- run `SelfTest` (the same checks as ContentCheck plus a resource-resolution report)

## 13. Persistence
`SaveStore` writes JSON atomically to `Application Support/JiakBa/save.json` whenever a checkpoint is reached, a page is sealed, a setting changes, or the app goes to the background. The file is versioned with a migration stub. A corrupted save leads to a backup and a fresh start, never a crash.

## 14. Localisation
- All UI strings live in `Content/Strings_UI.swift` as `LText` constants. A `Text(_ l: LText)` helper reads `state.settings.lang`. The language can be switched in the app at any time, separately from the system language.
- Burmese uses the system font fallback (Myanmar script, Unicode). Never use Zawgyi.
- In DEBUG only, unverified non-English strings get a dotted underline. `ContentCheck` prints a **translation review sheet** (`docs/TRANSLATION_REVIEW.md`, generated) for native speakers to correct.

## 15. Optional iOS 26 extras (stretch goal; never needed for the demo)
- `Optional/HandoverNote.swift`, inside `#if canImport(FoundationModels)`, `if #available(iOS 26, *)`, and only when `SystemLanguageModel.default.availability == .available`. It writes a short English "note for the family" from the day's events, such as "asked for water 3×". It falls back to a deterministic template. The UI labels which one was used.
- Don't use SpeechAnalyzer (there's no Hokkien model) or the Translation framework (language packs may be missing). Ship human-verified strings instead.
