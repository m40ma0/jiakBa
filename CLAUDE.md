# CLAUDE.md — Jiak Ba? (食飽未？)

You are building **Jiak Ba?**, an offline, immersive 2D story game for iPad and iPhone. It is a **Swift Playground app project (`.swiftpm`)** entered in the Asia Student App Challenge, which is judged on **Innovation, Creativity, Social Impact and Inclusivity**. The full specs are in `docs/`. Before each phase, read the docs that phase names. This file holds the rules for every session.

## Pitch
Siti has just arrived in Singapore to care for Ah Ma, 84, who speaks only Hokkien. You walk through a living HDB estate: a cutaway block, the lift, the void deck and the kopitiam. You learn Ah Ma's language the way a newcomer really does, **from context**. Each word you work out "unblurs" more of her speech and becomes a card on a **real-life Talk Board** that speaks Hokkien in **your own family's recorded voices**. The game is where you practise. The Talk Board, the Ear and the Memory Wall are the tools families keep using after that.

## Repo layout (run Claude Code from the repo root)
```
JiakBa/                          ← repo root (git)
  CLAUDE.md  KICKOFF_PROMPT.md  RECORDING_SCRIPT.md
  docs/      GAME_DESIGN.md  TECH_SPEC.md  CONTENT.md  BUILD_PLAN.md
  PROGRESS.md                    ← you maintain: phase status, decisions, known issues, content requests
  AI_USAGE_LOG.md                ← you append after every phase (AI-use disclosure)
  tools/                         ← macOS-only scripts (Create ML, content check). NEVER inside the .swiftpm
  data/ear/{raw,train,test,noise}/…   ← classifier audio (not shipped)
  recordings/                    ← raw family recordings (never delete; keep out of public remotes)
  shots/                         ← simulator screenshots for review
  JiakBa.swiftpm/                ← THE APP (opened in Swift Playground)
    Package.swift
    App/  Game/  UI/  Systems/  Model/  Content/  Resources/{Voices,SFX,Models,Art}
```

## Non-negotiable rules
1. **Offline.** No network calls, remote URLs, analytics or package dependencies. Every asset ships inside the package.
2. **Swift Playground 4.7 compatible** (rules below). When unsure, use the boring API.
3. **The 3-minute Prologue** (docs/GAME_DESIGN.md §7) delivers every "wow" moment in ≤ 3:00. It shows no permission prompt and needs no microphone, network or Apple Intelligence. It must also work in the iOS Simulator.
4. **Never fake ML.** The Ear runs the real Core ML / SoundAnalysis model on bundled clips. If the model is missing, show an honest "listening model not installed" state. Never present a scripted result as a detection.
5. **Language content is data**, never hard-coded in views. Every Hokkien line and every non-English string carries `verified`. Never set `verified = true` yourself. **Never invent Hokkien.** If you need a line that isn't in docs/CONTENT.md, add it to `PROGRESS.md › Content requests` and use an existing line for now.
6. Never delete, rename or overwrite anything in `recordings/`, `data/` or `Resources/Voices/` without asking me first.
7. **Accessibility is a feature, not polish.** Every interactive thing must be reachable with VoiceOver, Switch Control and a keyboard. All SwiftUI text uses Dynamic Type. Respect Reduce Motion. Never carry information by colour alone. No flashes faster than 3 per second.
8. **Respectful representation.** Siti is competent and has her own life. Ah Ma keeps her dignity. Dementia is shown with care. No jokes about accents, nationality or age.
9. After every green phase: `git add -A && git commit -m "Phase N: <summary>"`.

## Swift Playground compatibility rules
- **Don't regenerate `Package.swift`.** Swift Playground created it. Keep its `swift-tools-version`, product and target structure. You may only add `resources: [.process("Resources")]` to the target and a microphone capability (docs/TECH_SPEC.md §1). If Swift Playground rejects the manifest after an edit, revert it and tell me.
- There is one target with `path: "."`, so **every .swift file under JiakBa.swiftpm/ gets compiled**. Never put macOS-only code (CreateML, AppKit, scripts) in it.
- No asset catalogs, storyboards, `.xcassets` or Info.plist edits. Art is drawn in code (`ArtFactory`). Audio and ML files live in `Resources/`.
- Look up resources **only** through `ResourceLocator`, which searches the main bundle, nested resource bundles, then a cached recursive filename index. Every resource filename is globally unique, e.g. `ahma_u_p02.m4a`.
- **Core ML:** ship the model as `Resources/Models/AhMaEar.mlmodelbin` (a renamed `.mlmodel`) so no build step touches it. At runtime, copy it to a temporary `.mlmodel`, run `MLModel.compileModel(at:)` and cache the `.mlmodelc` in Application Support.
- **No macros** unless I confirm they compile on my Swift Playground. Use `ObservableObject`/`@Published` (not `@Observable`), Codable JSON (not SwiftData), and no `#Preview`.
- **Swift 6 strict concurrency.** Swift Playground 4.7 ships Swift 6, so write code that compiles cleanly under strict concurrency. UI, SpriteKit and game state are `@MainActor`. Models are `Sendable` structs. AVFoundation and SoundAnalysis callbacks hop to the main actor with `Task { @MainActor in … }` and carry only Sendable values.
- **No realtime audio render closures** (`AVAudioSourceNode`). For procedural sound, pre-render into `AVAudioPCMBuffer` off the main actor and play it through `AVAudioPlayerNode`.
- **SpriteKit + SwiftUI only.** Don't use SceneKit; it is soft-deprecated.
- Guard haptics with `CHHapticEngine.capabilitiesForHardware().supportsHaptics`, since most iPads and Macs have none.
- Put every iOS 26-only API behind `if #available(iOS 26, *)` with a fallback. Keep the deployment target Swift Playground set (≥ iOS 17).
- Landscape only. Audio session `.playback` so sound plays with the silent switch on. Switch to `.playAndRecord` only while recording or listening live.

## Architecture (details in docs/TECH_SPEC.md)
- `App/`: `JiakBaApp` (@main) and `RootView` (routes: Title, Game, RealLife, Settings, About).
- `Game/` (SpriteKit): `WorldScene`, `Layers`, `Segment`/`Portal`/`Pathfinder`, `CharacterNode`, `NPCDirector`, `CameraRig`, `LightingSystem`, `WeatherSystem`, `ArtFactory`, `MomentDirector`.
- `UI/` (SwiftUI overlays): `DialogueView` (token unblurring), `JournalView` (decipher pages), `TalkBoardView`, `EarView`, `PhoneView`, `MemoryWallView`, `VoiceStudioView`, `ExplorePanel` (VoiceOver/Switch Control navigation), `CaptionView`, `ChoiceView`, `EndCardView`.
- `Systems/`: `GameState` (ObservableObject, the single source of truth), `SaveStore`, `AudioDirector`, `SoundSynth`, `VoiceBank`, `EarService`, `ModelStore`, `RecorderService`, `L10n`, `ResourceLocator`, `Haptics`, `WorldClock`, `Tuning`.
- `Model/`: Foundation-only Sendable structs (Word, Utterance, Token, JournalPage, Moment, MomentStep, WordProgress, SaveGame, VoicePack, MemoryRecord, LText).
- `Content/`: Foundation-only static data (`Words.swift`, `Utterances.swift`, `Pages.swift`, `Responses.swift`, `Clues.swift`, `Moments_Prologue.swift`, `Moments_Ch1.swift`, `Moments_Daily.swift`, `Strings_UI.swift`, `CareTips.swift`, `Stats.swift`).
- **SpriteKit never owns game logic.** It renders `GameState` and sends intents. `Model/` and `Content/` import only Foundation, so `tools/content_check.sh` can compile them on macOS.

## Verification loop (every phase)
1. Run `tools/content_check.sh`. It compiles Model and Content with `swiftc` and checks references, translations and audio IDs.
2. If Xcode is installed, build for the iOS Simulator (docs/TECH_SPEC.md §12) and fix every error and warning you introduced.
3. If the Simulator works, install, launch, run `xcrun simctl io booted screenshot shots/<phase>.png`, **look at the screenshot**, and fix what looks wrong.
4. Tell me exactly what to test in Swift Playground (≤ 5 steps) and what I should see.
5. Update `PROGRESS.md`, append to `AI_USAGE_LOG.md`, commit.

## Style
- Keep files under ~400 lines and mark sections with `// MARK:`. Use English identifiers; Hokkien appears only in `Content/`.
- Comments explain *why*. Put tunable numbers (speeds, timings, colours, volumes) in `Tuning.swift`.
- When the spec is ambiguous, pick the simplest option that serves the 3-minute Prologue, log it in PROGRESS.md, and keep going.
- Never claim something works without running the checks above. If you couldn't verify something, say so plainly.
