# Jiak Ba? — Progress

## Implementation status

The app source now covers the story, world, learning loop, recording tools, accessibility controls and submission support files. This is an **unverified implementation handoff**: Swift Playground, Xcode, audio hardware and intended-user sessions have not been run. The user will do the end-to-end app test after implementation.

- [x] Phase 0 — Swift Playground app structure, navigation, save store, resources and content-check tooling
- [x] Phase 1 — Connected world map, player movement, camera, Explore panel, keyboard shortcuts and game-controller D-pad movement
- [~] Phase 2 — Procedural HDB, flat furnishings, neighbourhood props and puppet characters; the papercut art overhaul is source-complete but has no screenshot or frame-time review
- [~] Phase 3 — Story clock, lighting, rain, NPC schedules, first/repeat lift rides and memory/garden hooks; scene timing is source-complete but unreviewed
- [~] Phase 4 — Local voice resolution, captioned babble, synthesized ambience/music/SFX, volume controls and visual sound cues; audio uses AVAudioPlayer rather than the specified shared AVAudioEngine and has no indoor low-pass mix
- [x] Phase 5 — Draft lexicon, dialogue, clues, Journal, Talk Board, shared-word behavior, review scheduling and save integration
- [~] Phase 6 — Playable Prologue state flow, story beats, end card and honest Ear-missing path; the separate MomentDirector DSL is not yet wired to this flow
- [~] Phase 7 — SoundAnalysis/Create ML integration, result confirmation into Journal cards and preparation scripts are present; no family data/model exists to train or measure
- [~] Phase 8 — Real Life Mode, two voice packs, consent-gated Voice Studio with input meter, two-sided searchable Talk Board with favourites, Repeat/Slow and share/print, and local Memory Wall; voice packs and memory photos need user-supplied content
- [~] Phase 9 — Chapter 1, Daily Breakfast, simulated debug days, kopi-cup streak shelf, per-day challenges, growing garden and three short stories each for Uncle Lim, the aunties and Ah Huat; full story timings and garden behavior remain unreviewed
- [~] Phase 10 — Accessibility controls and human test scripts are present; VoiceOver, Switch Control and participant tests remain unrun
- [~] Phase 11 — About/source/AI/privacy disclosure and content safeguards are present; screenshots, performance profiling and judge-proofing remain unverified
- [ ] Phase 12 — Freeze, clean-copy archive and submission have not been prepared; set `Tuning.debugEnabled` back to `false` after testing

## Decisions

- The Overhaul Spec originally gated parts one at a time. The user later authorized completing all remaining parts in one pass, with separate checks and commits for review.
- The manifest keeps its generated product name; only the requested resources, landscape and microphone settings were added. It still names the product “My App”.
- Hokkien and non-English text remain draft content; no verified flags were added.
- The app has no network code. The Prologue does not ask for microphone access. Live Ear and Voice Studio recording show an explanation and request permission only after the user continues.
- The debug menu is enabled for the current testing pass (`Tuning.debugEnabled = true`); Phase 12 includes restoring it to `false`.
- The Ear can add only installed family-model labels at 60% confidence or higher to the Body Journal page; built-in SoundAnalysis labels are never treated as Hokkien words.
- Voice credits read the local Family and Helper pack manifests. Burmese cannot be selected because the kit supplies no Myanmar UI or phrase translations.
- `tools/ContentCheck.swift` includes chapter, daily, neighbour-story and translation checks and generates the review sheet. Part A's content check ran; the required family audio remains missing.
- Family recordings and the trained Ear model are absent. The app displays a captioned synthetic placeholder for missing voices and a no-prediction state for the missing model.
- Core and full Catalyst source typechecks have been run. Swift Playground launch, device, content-check and participant tests remain unrun; no phase is claimed as runtime-validated.

## Known setup and content needs

- Project: [JiakBa.swiftpm](JiakBa.swiftpm). The copy is in this repository; the original Swift Playgrounds iCloud project remains in place.
- The current developer directory is `/Library/Developer/CommandLineTools`; Xcode and Simulator checks were unavailable at implementation time.
- No audio files are present in `recordings/`, `data/ear/raw/` or `data/ear/noise/`; no trained model or bundled voice is installed.
- Confirm the actual Singapore ASAC submission date with its organizers. The supplied 8 Jan 2027 freeze date is provisional.
- Have native speakers review the Hokkien, Indonesian and Filipino drafts. Ask a Burmese speaker to create and review Myanmar text before adding that language. Keep wording corrections and consent/credit notes.
- Run `tools/content_check.sh` after adding recordings and before app testing. It will report missing required Prologue audio until those files are installed.
- Run the helper and senior sessions in [docs/USER_TEST_SCRIPT.md](docs/USER_TEST_SCRIPT.md), then record only issues and quotes that participants consent to share.

## Content requests

- Obtain consented family line recordings and multi-speaker, held-out Ear recordings before bundling voice audio or claiming model accuracy.
- Ask a Singapore Hokkien speaker to review every Hokkien line and word, including the dialect spellings and care phrases; keep all verification flags false until that review happens.
- Ask native Indonesian and Filipino speakers to review their drafts. Burmese UI and phrase text are currently blank, so do not present fallback English as Burmese.
- Provide native-speaker-approved content for the Talk Board concepts “lonely”, “happy” and “call my family”; the pictograms are present but there are no reviewed word entries to attach.

## Overhaul Part A — 2026-12-18

- Reworked the Prologue card so its reply and continue controls stay pinned, removed beat timing labels, and made story transitions wait for Siti to walk to the next zone. The SpriteView now fills the game view; SwiftUI overlay regions are excluded from world-tap handling.
- Added the level-seven cutaway wall, window, floor, skirting, room dividers, ceiling lamp, seated-table layout and a moving lift with five neighbour vignettes. Flat characters now fill about 18–20% of the visible world height at the requested focus zoom; the flat number sits clear of the plants.
- Added the post-reply `u_p03` payoff and “Shared word!” marker, a red seal animation, distinct eat/full pictograms, high-contrast reply controls without IDs, and a more readable title screen.
- `tools/typecheck.sh` passed the Package.swift check and the full 61-file Catalyst check using the Swift Playground SDK/plugin. The script prints `sandbox-exec: sandbox_apply: Operation not permitted` warnings, but exited 0.
- `tools/content_check.sh` ran and exited 1 because the required family audio files are absent; it listed draft strings as unverified and generated `docs/TRANSLATION_REVIEW.md`. No verification flags were changed. Part B improves the script to use Swift Playground's SDK and a temporary module cache, avoiding a Command Line Tools SDK/compiler mismatch.
- Command Line Tools are selected (`xcode-select -p` returns `/Library/Developer/CommandLineTools`), so this environment did not provide an Xcode simulator run. Swift Playground runtime testing remains with the user.

## Overhaul Part B — Design system

- Added semantic SwiftUI tokens for the 4-point spacing scale, radius scale, Dynamic Type font roles, GAME_DESIGN §12 palette, warm elevations and common layout sizes. Replaced the old app/UI Palette and migrated screen colour, font, spacing and button styling to the shared tokens.
- Added JBCard, JBButton variants/sizes with pressed feedback and guarded haptics, JBChip, JBSheet, JBToast, JBHUD, JBStoryCard, JBTokenView, JBMeaningCard, JBSeal and JBProgressDots. The Prologue uses the pinned-control story card, the game HUD collapses to icons when narrow, Dialogue uses the shared token component and Journal meaning cards show their state.
- Added Motion presets and a Debug-menu Design Gallery with component examples and states. The root debug pass asserts WCAG contrast of the defined text/background pairs.
- `tools/typecheck.sh` passed the Package.swift check and the full 64-file Catalyst check with the Swift Playground SDK/plugin. Sandbox warnings were printed by Swift macros; the command exited 0.
- `tools/content_check.sh` compiles with Swift Playground's SDK and an isolated module cache. It exits 1 for the known ten missing Prologue clips and unverified draft translations; it found no content reference errors. No family recordings were added.
- No simulator, Swift Playground launch or screenshot review is available in this environment; Part B's visual layout remains unverified at 1024×768.

## Overhaul Part B2 — SwiftPieces compatibility review

- Reviewed the SwiftPieces registry and source for the suggested matches: Toast, Elastic Button, Flip Card, Read-Along Text, Text Reveal, Odometer, Status Morph, Page Dots, Step Trail, Choice Group and Drag to Dismiss. SwiftPieces documents these as individual Swift files under MIT + Commons Clause, with iOS 17 baselines and no package dependency.
- The inspected sources use UIKit APIs for adaptive colors or touch handling (including `UIColor`, `UIViewRepresentable` and UIKit gesture recognizers). The project rule keeps UIKit in `Platform.swift`, and Part B2 permits only removing preview blocks from copied pieces. No piece met both constraints, so no third-party code was added, no license attribution is required in About, and the existing JB wrappers remain the app components.
- No SwiftPieces package was installed. The full Catalyst type-check is rerun for this part; Swift Playground runtime behavior remains unverified.

## Overhaul Part C — Motion system

- Added named snappy, gentle, bouncy and fade animations with Reduce Motion versions. Overlays enter from a 16-point offset and fade; panel, toast and sound-cue dismissal use the faster spring preset. Card collections in Journal, Daily Breakfast, Talk Board and Memory Wall stagger by 40 ms.
- Unknown Dialogue words animate from blur 6 and scale 0.9 to clear full size, staggered 80 ms by token order. The translated line fades and rises after the words are known.
- The seal uses a bouncy drop, short dust burst, three-frame tilt and guarded medium haptic. Warmth changes pulse and glow the lantern, animate the number, and use a guarded soft haptic.
- `tools/typecheck.sh` passed the Package.swift check and the full 65-file Catalyst check. The macro plugin printed sandbox warnings; exit status was 0.
- `tools/content_check.sh` compiled then exited 1 for the known ten missing Prologue audio clips and unverified draft translations. No family recordings or verification flags were changed.
- No simulator or Swift Playground run was performed; animation feel and frame time remain unmeasured.

## Overhaul Part D — World art

- Rebuilt the HDB facade and flat walls with vertical gradients, ink outlines, paper-grain overlays, foundation shadows, non-uniform windows, corridor rails/gates, laundry poles and plants. Added terrazzo, room colors, rattan seating, altar/lamp, TV flicker, ceiling fan, photo frames, steam and dust.
- Replaced the single silhouette character with a jointed puppet: blinking face, breathing, gait, opposing arms and legs, head bob, step squash, shadow, turn animation, seated Ah Ma, and her slower walking-stick gait.
- Added far and middle parallax, subdued foreground parallax, dawn bird, two rain depths, ground splashes, fading puddles, clearing-weather roof drips, soft lightning, time-of-day tint, additive lamp/window glows, moonlight and dusk window sequencing.
- `tools/typecheck.sh app` passed the Package.swift check and all 66 Catalyst app sources using Swift Playground's SDK and plugin. The plugin emitted sandbox warnings; the command exited 0.
- `tools/content_check.sh` compiled then exited 1 for the known ten absent Prologue audio files and draft strings that remain unverified. It reported no new content reference errors.
- No Swift Playground launch, screenshot review or frame-time measurement was available; appearance and performance remain unverified.

## Overhaul Part E — Game feel

- Added tap ripples, destination markers that fade on arrival, spring camera follow with look-ahead, gentle dialogue focus/zoom, and a return zoom after playback. Reduce Motion swaps travel and pulsing for short fades or immediate camera changes.
- Clue glows pulse on a 1.2-second cycle, nearby clues emit sparkles, and a picked clue card follows a half-second arc into the tray. Added gentle tap, pickup/drop, wrong-match, seal, lantern and page-turn sounds, with guarded haptics.
- Prologue lines now autoplay and advance 1.2 seconds after their estimated audio duration when the player has not interacted. The response-gated lines wait for the required choices; the next beat still starts by walking and advances on arrival.
- `tools/typecheck.sh app` passed the Package.swift check and all 66 Catalyst app sources with Swift Playground's SDK/plugin. The plugin emitted sandbox warnings; exit status was 0.
- `tools/content_check.sh` compiled and reported the known ten missing Prologue audio files and unverified draft translations. No content reference errors or new language strings were added.
- No Swift Playground run, screen recording, screenshot review, or frame-time measurement was available. Prologue pacing and camera feel need the user's in-app test.

## Asset locations

- Local family recordings: `recordings/raw/` (excluded from Git)
- Bundled app recordings: `JiakBa.swiftpm/Resources/Voices/`
- Ear training/test/noise audio: `data/ear/`
- Trained model: `JiakBa.swiftpm/Resources/Models/AhMaEar.mlmodelbin`
- Training tools: `tools/process_voice.swift`, `tools/slice.swift`, `tools/augment.swift`, `tools/train_ear.swift`

## Swift Playground gotchas

- The `.iOSApplication` arguments in `JiakBa.swiftpm/Package.swift` must follow AppleProductTypes declaration order. Put `capabilities` after `supportedInterfaceOrientations` to avoid “Incorrect argument labels in call”.
- Swift Playground does not generate `Bundle.module`; `ResourceLocator` searches the main bundle, nested resource bundles, then its filename index.
- Open the repository copy at `JiakBa.swiftpm`; the package product label remains “My App” until renamed in Swift Playgrounds.
- No app build or runtime validation has been done yet. Record any Swift Playground-specific issue here after the user's end-to-end test.
