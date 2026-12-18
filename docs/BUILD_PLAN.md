# Jiak Ba? — Build Plan (18 Dec 2026 → submit 8 Jan 2027)

> **Deadline caveat:** the Singapore ASAC submission date wasn't published anywhere the research could read. The sister Malaysia edition takes submissions on 9–13 Jan and the Singapore showcase is on **23 Jan 2027**, so this plan **freezes on Fri 8 Jan**. **Confirm the real date on the ASAC Notion or Discord today** and shift the plan if needed.

## Step 0: one-time setup (you, about 30 min, today)
1. Install **Xcode** from the Mac App Store, alongside Swift Playground 4.7. Even though you'll test in Swift Playground, Xcode lets Claude Code compile the project and take Simulator screenshots itself, which makes it far more reliable. It also provides `swift` for the Create ML training script.
2. Make the repo: `mkdir ~/JiakBa && cd ~/JiakBa && git init`.
3. In **Swift Playground → File → New App**, name it **JiakBa**, and save or move it to `~/JiakBa/JiakBa.swiftpm`. Run it once (it shows "Hello, world") and close it.
4. In the app's **App Settings → Capabilities**, add **Microphone** with the text: *"Jiak Ba? listens only when you press Listen or Record. Audio never leaves this device."* Set orientation to **landscape**.
5. Copy this kit into `~/JiakBa/`: `CLAUDE.md`, `KICKOFF_PROMPT.md`, `RECORDING_SCRIPT.md` and `docs/`.
6. Create `recordings/raw/`, `data/ear/raw/`, `data/ear/noise/` and `shots/`.
7. `cd ~/JiakBa && claude`, then paste `KICKOFF_PROMPT.md`.
8. **Book your recording sessions now.** Christmas and the weekend (24–27 Dec) are your best chance to record Ah Ma or relatives. See RECORDING_SCRIPT.md.

## Timeline at a glance
| Dates | Phase | You'll be able to test… |
|---|---|---|
| Fri 18 Dec | 0 Skeleton | App launches to a title screen in Swift Playground |
| Sat 19 – Sun 20 | 1 World engine (greybox) | Tap-to-walk from the bus stop → lift → flat, camera follow |
| Mon 21 – Tue 22 | 2 Art | The estate looks like a papercut diorama; characters walk and blink |
| Wed 23 | 3 Living world | Time of day, the storm, NPC routines, lift vignettes |
| Thu 24 – Fri 25 | 4 Audio | Rain, koel, lift ding, footsteps, music, babble voices |
| **Thu 24 – Sun 27** | **You: record family** | (RECORDING_SCRIPT.md) |
| Sat 26 – Sun 27 | 5 Language core | Blurred speech, clues, Journal sealing, in-game Talk Board |
| Mon 28 – Wed 30 | 6 Moments + **Prologue** | The full 3-minute Prologue, start to end card |
| Tue 29 – Fri 1 Jan | 7 Ear (train + integrate) | The real model analysing Ah Ma's clip |
| Fri 1 – Sat 2 | 8 Real Life Mode | Two-sided Talk Board, Voice Studio, Memory Wall |
| Sun 3 – Mon 4 | 9 Chapter 1 + Daily + Garden | The kopitiam chapter and the daily breakfast loop |
| Tue 5 – Wed 6 | 10 Accessibility, languages, **user tests** | VoiceOver run-through; feedback from a helper and a senior |
| Thu 7 | 11 Polish + judge-proofing | Clean-install test, offline, Simulator, size |
| **Fri 8 Jan** | **12 Freeze and submit** | Submitted ZIP, write-up, demo video |
| 9–23 Jan | Showcase prep | Pitch and demo device for 23 Jan |
| 8–28 Feb | SSC 2027 version | Optional: individual-work English version |

**Cut line:** if you're behind on Sun 3 Jan, shrink Chapter 1 to *the kopi order plus the stall memory* and make the garden a single pot. **Never cut:** Prologue polish, the honest Ear, the real-life Talk Board, or accessibility.

---

## Phase 0: Skeleton (Fri 18 Dec)
**Paste:**
> Phase 0. Read CLAUDE.md, TECH_SPEC §1–§3, §12 and §14. Then:
> 1. Make only the allowed edits to `JiakBa.swiftpm/Package.swift`: add resources, and add landscape orientation and the mic capability *if* they're missing. Show me the diff before saving.
> 2. Create the folder structure from TECH_SPEC §2 with these working files: `JiakBaApp`, `RootView` (Title / Game / RealLife / Settings / About routes), `TitleView` (title text, language picker, Begin, Real Life Mode, all placeholder styling), `GameState`, `Settings`, `L10n` plus `LText`, `ResourceLocator`, `Tuning`, `SaveStore` (load and save an empty SaveGame), and `DebugMenu` (5 taps on the title logo).
> 3. Create `tools/content_check.sh` and `tools/ContentCheck.swift` (skeleton: compiles Model+Content and prints counts).
> 4. Verification loop, then commit.

**Done when:** it opens and runs in Swift Playground and shows the title screen; Begin goes to an empty game screen; the language picker switches the title text; content_check runs; it builds in Xcode if Xcode is installed.

## Phase 1: World engine, greybox (19–20 Dec)
**Paste:**
> Phase 1. Read GAME_DESIGN §5–§6.1 and TECH_SPEC §3, §6, §8 (GameScreen, ExplorePanel). Build the world with **grey boxes only, no art yet**:
> - `WorldScene` with all the layers and parallax; `SceneHolder`; the 720-unit camera scale.
> - `WorldBuilder` laying out every MVP segment and portal: bus stop, walkway, void deck, lift (L1 and L7), L7 corridor, the flat's 4 rooms, kopitiam. Labels go in `Content/` or `Strings_UI`.
> - `Pathfinder` (BFS) and tap-to-walk across segments and portals; keyboard and controller support; `CharacterNode` as a grey capsule with a facing direction.
> - `CameraRig` (spring follow, look-ahead, clamps, focus shot, Reduce Motion cut) and the **lift ride** cinematic (6 s, skippable after the first time).
> - Interactables registry, plus `ExplorePanel` (Nearby and Go-to) shown when VoiceOver or Switch Control is running, with a debug toggle to show it anyway.
> - The debug overlay: FPS, node count, current segment.
> Verify, screenshot each zone, commit.

**Done when:** from the bus stop you can tap your way into Ah Ma's bedroom and back out to the kopitiam with no dead ends; the Go-to menu works with VoiceOver; it holds 60 fps on device.

## Phase 2: Art pass (21–22 Dec)
**Paste:**
> Phase 2. Read GAME_DESIGN §4, §12 and TECH_SPEC §7. Implement `ArtFactory` with every primitive listed in §7 and the palette exactly as in §12. Replace all the grey boxes:
> - the cutaway HDB block (12 floors, window grid, corridors, railings, gates, laundry poles); the flat interior (kitchen, altar, TV, rattan chair, the photo wall, the bedroom, a fan); the void deck (letterboxes, chess table, bench); the walkway; the bus stop; the rain tree; the kopitiam (4 signboards, tiles, round tables with tissue packets, fans, tray return)
> - far and mid parallax silhouettes; paper grain; soft shadows
> - puppet characters (`CharacterLook`) for Siti, Joy, Hnin, Ah Ma, Jun, Uncle Lim, Ah Huat, Mr Rajan and Kak Wati, with walk, idle breathing, blinking and a mouth-flap API
> - all `ConceptID` pictograms and the chop-seal texture
> - the PNG override hook
>
> Prewarm textures during the title screen; the title must still appear within 2 s. Screenshot every zone at 3 times of day (fake the tint for now). Critique your own screenshots against §12 and do one improvement pass before you stop.

**Done when:** a screenshot looks like a cohesive illustration, not programmer art; there's no `SKShapeNode` in steady state; launch-to-title is under 2 s on device.

## Phase 3: Living world (23 Dec)
**Paste:**
> Phase 3. Read GAME_DESIGN §5, §9 (item 4), §12 (lighting) and TECH_SPEC §6.
> - `WorldClock` (real time by default, plus story overrides and a debug slider)
> - `LightingSystem` keyframes: sky gradient, multiply tint, lamp glows, the block's windows flicking on at dusk, stars
> - `WeatherSystem` storm sequence (clouds roll in, wind sways laundry and trees, rain particles and splashes, thunder flashes with a Reduce Motion variant, clearing with steam and drips)
> - `NPCDirector` schedules (chess in the afternoon, taichi aunties at dawn, the wok toss at lunch, the kopitiam busier at mealtimes)
> - lift-ride and night-window `Vignettes`
> - laundry and trees respond to the wind
>
> Screenshot dawn, noon, the storm, dusk and night.

**Done when:** scrubbing the time slider from 06:00 to 22:00 looks beautiful at every step; the storm plays start to end; Reduce Motion shows no flashes.

## Phase 4: Audio (24–25 Dec)
**Paste:**
> Phase 4. Read GAME_DESIGN §13 and TECH_SPEC §9.
> - `AudioDirector` (buses, session handling, indoor low-pass)
> - `SoundSynth` with every recipe in the §9 table, pre-rendered off-main and cached
> - zone ambience beds with cross-fades; weather audio tied to `WeatherSystem`; footsteps per surface
> - lift ding, seal thunk, UI clicks
> - `MusicDirector` (Karplus–Strong pentatonic, with a Warmth layer)
> - `VoiceBank.resolve` (family pack → bundled → babble) with a mandatory caption on babble; lip flap from RMS
> - an audio debug panel (per-bus volume, solo)
>
> Check: no audio work on the main thread during gameplay, no realtime render closures, and it plays with the silent switch on.

**Done when:** a walk from the bus stop in the rain into the flat *sounds* like Singapore; the koel plays at dawn; the voices are clear above the ambience.

## Phase 5: Language core (26–27 Dec)
**Paste:**
> Phase 5. Read GAME_DESIGN §6.2–§6.5 and §6.9, TECH_SPEC §4, §8 (Dialogue/Journal/TalkBoard) and §13, and **all of CONTENT.md**.
> - The `Model/` types exactly as in TECH_SPEC §4.
> - Transcribe CONTENT.md into `Content/` (Words, Pages, Utterances, Responses, Clues, CareTips, Stats, Strings_UI), with `verified: false` on all Hokkien and non-English text.
> - `DialogueView` and `TokenView` (the unblurring rules, Replay, Slow, Read aloud, accessibility labels).
> - The clue system (glowing clues fly a card into the tray).
> - `JournalView` (drag and drop plus tap-tap, Seal with `SealAnimation`, hint escalation after 2 and 4 tries).
> - Shared-word instant learning with its badge.
> - In-game `TalkBoardView`. `SpacedRepetition` (Leitner, intervals 0/1/3/7/14 days).
> - Save integration.
> - Extend `ContentCheck` to every check in TECH_SPEC §12.
>
> Make a throwaway debug moment that decodes *jiak* and *ba* to prove the loop end to end.

**Done when:** content_check is green; in the debug moment, blurred tokens become meanings after sealing and stay known after you relaunch; VoiceOver reads the dialogue sensibly.

## Phase 6: Moment engine + the Prologue (28–30 Dec)
**Paste:**
> Phase 6. Read GAME_DESIGN §7 and TECH_SPEC §5. Implement `MomentDirector` with every `MomentStep` (continuations, checkpoints and resume, debug skip). Then script `m_prologue` in `Moments_Prologue.swift` beat by beat from the §7 table. Use the real line IDs; until the real recordings arrive, the babble fallback with captions stands in. Also build:
> - `CaptionView`, `HintToast`, `EndCardView`, `SoundCueOverlay`
> - the memory flashback (sepia effect node) and the Memory Wall frame unlock
> - the Ear step wired to a **placeholder state that clearly says "listening model not installed yet"** (the real model comes in Phase 7)
>
> Time three full run-throughs from a clean save. Report the timings per beat. Tighten anything that pushes the total past 3:00.

**Done when:** a first-time player gets from Begin to the end card in 2:40–3:00 with no confusion, and the build has no permission prompts.

## Phase 7: The Ear (29 Dec – 1 Jan; needs your recordings)
**You first:** put keyword recordings in `data/ear/raw/<class>/` and 3–5 minutes of household noise (kitchen, TV, fan, rain, other talk) in `data/ear/noise/`, as RECORDING_SCRIPT.md §4 describes.
**Paste:**
> Phase 7. Read GAME_DESIGN §6.6 and TECH_SPEC §10.
> 1. Write `tools/slice.swift`, `tools/augment.swift` and `tools/train_ear.swift`. Run them. Print per-class precision and recall and the confusion matrix. Save `tools/ear_metrics.json`. If a class is below 70% recall, tell me which recordings to add instead of tuning blindly.
> 2. Copy the model to `Resources/Models/AhMaEar.mlmodelbin`. Implement `ModelStore`, `EarService` (file and live, plus the built-in `.version1` classifier) and `EarView` with every state.
> 3. Wire the Prologue Ear step to bundled `ahma_u_p04.m4a`. The UI must show the model's real outputs.
> 4. Test with the model file removed: you must see the honest "model not installed" state, and no crash.

**Done when:** in the Simulator, with no microphone and Apple Intelligence off, the Prologue's Ear shows real confidences for *tia* and *kha*; live listening works on a device after the permission explanation; the measured accuracy is written in PROGRESS.md.

## Phase 8: Real Life Mode, Voice Studio, Memory Wall (1–2 Jan)
**Paste:**
> Phase 8. Read GAME_DESIGN §6.10 and §10, and TECH_SPEC §11.
> - `RealLifeView` hub; the two-sided `TalkBoardView` ("Flip to Ah Ma" with giant pictograms that play the helper's language: the helper's own recording if present, otherwise an installed TTS voice, otherwise text with an icon only)
> - `RecorderService` and `VoiceStudioView` (line list from Content, record / play / re-record, a speaker tag, a consent checkbox on the pack)
> - Packs resolve in `VoiceBank`, so a newly recorded line immediately replaces the in-game voice
> - `MemoryWallView` (record a memory, attach a photo with PhotosPicker); the memories appear on the in-game living-room wall
> - The mic permission explanation sheet; graceful states when permission is denied
> - "Nothing leaves this device" on every screen

**Done when:** you record r02 "Kha tia?" in Voice Studio and then hear *your* voice in the Prologue's Talk Board; a recorded memory shows up as a frame in Ah Ma's flat.

## Phase 9: Chapter 1, Daily Breakfast, corridor garden (3–4 Jan)
**Paste:**
> Phase 9. Read GAME_DESIGN §6.7, §6.8, §8 (Chapter 1) and §9.
> - Script `m_ch1` in `Moments_Ch1.swift`: the kopi order puzzle (build the order from cards at Ah Huat's stall, with kind retry reactions), the chope card, the bazaar-Malay shared-words scene with Rajan, the care choice (validate / redirect / contradict, with Kak Wati's k01 follow-up), the "Ah Ma's stall, 1968" memory, and the "Ho jiak!" ending.
> - `Moments_Daily.swift`: Breakfast picks due words from `SpacedRepetition` (3–5) plus 1 new word, and the kopi-cup streak on the kitchen shelf.
> - The Real-Life Challenge card, and corridor pots that grow when you mark a challenge done.
> - Neighbour stories (3 per NPC; English captions are fine for now).
> - Debug: "advance a day".

**Done when:** Chapter 1 plays through in 10–15 minutes; advancing the debug day 3 times shows different breakfast reviews and a growing garden.

## Phase 10: Accessibility, languages, real-user tests (5–6 Jan)
**Paste:**
> Phase 10. Read GAME_DESIGN §11 and §14 and TECH_SPEC §14. Audit, don't assume:
> 1. A full VoiceOver run of the Prologue using only the Explore panel. Fix every unlabeled or unreachable element.
> 2. Switch Control and keyboard-only runs.
> 3. The largest Dynamic Type size: no clipped text.
> 4. High contrast, Reduce Motion, and colour-blind simulation screenshots.
> 5. Sound cues for every audible event.
>
> Generate `docs/TRANSLATION_REVIEW.md` and hide unverified languages behind "More languages (draft)". Give me a written test script for one helper and one senior (10 minutes each, 5 questions). After I run it, I'll paste the notes back and you'll fix the top 5 issues.

**You:** test with **one helper** (Indonesian, Filipino or Burmese) and **one dialect-speaking senior**. Record short quotes, with their permission, for the write-up. Have helpers correct the translation review sheet.

## Phase 11: Polish and judge-proofing (7 Jan)
**Paste:**
> Phase 11. Run every item in "Judge-proofing and submission" below and report each as pass, fail or can't-verify, with evidence (screenshots or logs). Fix the failures. Then performance: profile the Prologue on device and remove hitches over 32 ms. Final art and audio pass on the Prologue only. Set `Tuning.debugEnabled = false`. Update the About screen (sources, voice credits, AI-use disclosure, the Ear's measured accuracy).

## Phase 12: Freeze and submit (Fri 8 Jan)
- Tag the commit `submission-v1`. Make a clean copy of `JiakBa.swiftpm` only (no `tools/`, `data/` or `recordings/`), zip it, and **check it's < 500 MB** (expect about 20–60 MB). Test the unzipped copy in Swift Playground **and** Xcode, in airplane mode.
- Record a 60-second demo video (screen recording of the Prologue) as backup.
- Write the submission text using the template below.

---

## Judge-proofing and submission checklist
- [ ] Launches to the title screen in under 2 s, with no permission prompt before the end card.
- [ ] The whole Prologue works in the **iOS Simulator** with **no mic, no network, Apple Intelligence off**.
- [ ] Works on iPad landscape *and* iPhone landscape; text doesn't clip.
- [ ] A first-time tester finishes the Prologue in ≤ 3:00 without help.
- [ ] Sound plays with the silent switch on, and captions cover every line.
- [ ] The Ear shows real model output on the bundled clip; the model-missing state is honest.
- [ ] Every Prologue line uses a **real recording** (babble only for background barks).
- [ ] `ContentCheck` is green: no missing references, every Prologue audio file present.
- [ ] VoiceOver can complete the Prologue; Dynamic Type at the max size works; Reduce Motion is respected.
- [ ] Only verified languages are offered by default.
- [ ] About screen: sources, voice credits (with consent), AI-use disclosure, accuracy figure, privacy statement.
- [ ] Debug menu disabled; no `print` spam; no placeholder text; no copyrighted music or images.
- [ ] ZIP < 500 MB; the unzipped copy opens in Swift Playground 4.7 and Xcode.

## Write-up template (adapt to the ASAC form)
1. **The person (2 sentences):** "My Ah Ma speaks Hokkien. Her helper, Kak ___, speaks ___. My generation speaks English…"
2. **The scale (1 sentence each, with sources):** 21.4% of citizens were 65+ in 2026; Chinese dialects as the main home language declined from 23.8% (2000) to 8.7% (2020); 323,800 migrant domestic workers were recorded in June 2026. Do not claim that the app reaches thousands until it has evidence.
3. **What it does (3 bullets):** the immersive decipher game; the real-life two-way Talk Board in family voices; the on-device Ear.
4. **Mapped to the criteria:** Innovation / Creativity / Social Impact / Inclusivity (reuse GAME_DESIGN §1).
5. **Technology:** SpriteKit, SwiftUI, SoundAnalysis + Create ML (accuracy X% on held-out speakers), AVFoundation synthesis, fully offline.
6. **Honest limits:** "It recognises N family-trained words. It is not a Hokkien translator." Translations were checked by ___.
7. **Testing:** quotes from the helper and senior testers.
8. **Credits and AI disclosure:** voice contributors; "Code written with the help of Claude Code; design, content decisions, recordings and testing by me." Keep `AI_USAGE_LOG.md` as evidence.

## Risk register
| Risk | Early sign | Fallback |
|---|---|---|
| Swift Playground rejects the manifest | The project won't open after Phase 0 | Revert; add capabilities through the Swift Playground UI; worst case, submit the Xcode build (allowed by ASAC) |
| Recordings late or few | Nothing in `recordings/` by 27 Dec | Prioritise the 6 Prologue lines + r01–r03; use babble with captions for the rest |
| Ear accuracy low | Recall < 70% | Fewer classes (tia, pang_jio, jiak, background); more speakers; honest UI |
| Performance on older iPads | < 50 fps in Phase 2 | Halve the particles, drop parallax layers, bake static zones into single textures |
| Behind schedule | Phase 6 not done by 31 Dec | Apply the cut line; Chapter 1 becomes a 3-minute scene |
| Content inaccuracy | Testers correct phrases | That's the point. Update CONTENT.md, re-record, credit the correctors |

## After submission
- **Showcase (23 Jan):** use a demo iPad with headphones and a 30-second pitch that starts from the person, not the tech. Let people play the first 60 seconds themselves.
- **Chapters 2–5,** CNY dressing (6 Feb 2027), a Cantonese pack, and Chinese, Malay and Tamil UI for families.
- **Swift Student Challenge 2027 (8–28 Feb):** individual work, English content, AI use disclosed. Fold in the showcase feedback.
- **Partners:** show it to CDE and the Singapore Hokkien Huay Kuan Cultural Academy, which already run dialect classes for helpers. The app reinforces those classes between lessons.
