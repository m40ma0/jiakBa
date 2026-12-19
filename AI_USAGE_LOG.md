# AI Usage Log

## 2026-12-18 — Project setup and app implementation

- An AI coding assistant read the supplied kickoff prompt, build plan, game design, technical specification, content catalogue, project rules and recording script.
- The assistant located and copied `JiakBa.swiftpm` into the repository while preserving the iCloud original. It added the requested microphone purpose text, landscape orientations and Swift package resource processing, while preserving the generated manifest's product name.
- The assistant wrote SwiftUI/SpriteKit app code, content models and draft English story text, persistence, accessibility controls, audio and recording flows, content/recording tools, and handoff documentation. Existing Hokkien, Indonesian and Filipino strings were treated as supplied drafts; Burmese text was not supplied. No translation or Hokkien was marked verified.
- The assistant browsed Apple Developer documentation while implementing Create ML and SoundAnalysis integration.
- The assistant checked the app's dated Singapore population, language, migrant domestic worker and dementia figures against current government, university and public-health sources, and replaced unsupported helper-care and dialect-class claims.
- No family recordings or trained model were supplied, so no voice processing, model training or accuracy claim was produced. The app describes these assets as missing and keeps babble placeholders labelled.
- No app build, automated test, content-check command or human user test was run. The user plans to test the complete app at the end.
- During a later source-only completion pass, the assistant added a confirmation action that routes qualifying family-model predictions into the Journal, made empty Burmese Helper voice lists explicit, surfaced Helper voice credits, added recording input meters and pack relationship metadata, improved journal hints and daily story selection, fixed lift/navigation state tracking, and added Talk Board share/print, both-side favourites, sequential phrase playback, Voice Studio prompts and PNG art overrides. No model data or test results were fabricated.

## 2026-12-18 — Overhaul Part A

- An AI coding assistant followed Part A of the supplied look, motion and feel spec. It pinned the Prologue controls, synchronized beat progression with walking, removed timing labels, built the level-seven cutaway and moving lift vignette, adjusted character scale and title contrast, and added the greeting payoff, red seal animation, and distinct eat/full symbols.
- The assistant ran `tools/typecheck.sh`; the Package.swift and full 61-file Catalyst checks passed with the Swift Playground SDK/plugin. The script emitted sandbox-application warnings but exited successfully.
- The assistant ran `tools/content_check.sh`. It exited 1 because the required family recordings are not installed and reported draft language entries as unverified; its generated translation review sheet was refreshed. No content was marked verified.
- No simulator or Swift Playground launch was run. The selected developer directory is Command Line Tools, and the user will test the app in Swift Playground. No later overhaul part was started.

## 2026-12-19 — Overhaul Part B

- An AI coding assistant added the shared SwiftUI design tokens, JB component wrappers, named motion presets and a Debug-menu Design Gallery, then migrated app screens from the old palette and hand-styled font/spacing/button values. It integrated the shared story card, compact HUD, dialogue token view, Journal meaning cards, sheet, toast and seal.
- The assistant ran `tools/typecheck.sh`; Package.swift and the full 64-file Catalyst source check passed using the Swift Playground SDK/plugin. Sandbox warnings were emitted by plugin execution.
- The assistant ran `tools/content_check.sh` using the app-matched SDK and an isolated module cache. It compiled and then exited 1 for the ten required but absent Prologue audio files. Draft translations remain unverified; no flags or user recordings were changed.
- The Debug contrast assertions cover defined text-on-surface pairs. No runtime visual review, simulator or Swift Playground launch was run.

## 2026-12-19 — Overhaul Part B2

- An AI coding assistant reviewed the official SwiftPieces registry and sources for Toast, Elastic Button, Flip Card, Read-Along Text, Text Reveal, Odometer, Status Morph, Page Dots, Step Trail, Choice Group and Drag to Dismiss. The public library states its free pieces are licensed MIT + Commons Clause and copied as individual Swift files, without a package dependency.
- The candidate sources inspected use UIKit APIs for adaptive colors or gesture handling. The app's existing compatibility rule confines UIKit to `Platform.swift`, and the overhaul spec allows only preview removal in copied pieces. No source was added, so there is no third-party piece attribution to add to About. The app keeps its own JB component implementations.
- No SwiftPieces CLI, package dependency or runtime network call was added. No component source was shipped.

## 2026-12-19 — Overhaul Part C

- An AI coding assistant added named motion presets, Reduce Motion fallbacks, 16-point overlay entrances, staggered screen cards, word reveal and translation transitions, a seal burst/wobble and a Warmth lantern pulse with guarded haptics.
- The assistant ran `tools/typecheck.sh`; Package.swift and all 65 Catalyst app sources passed using the Swift Playground SDK/plugin. Plugin sandbox warnings appeared, but the command exited 0.
- `tools/content_check.sh` compiled and reported the previously known missing Prologue recordings and unverified draft translations. No runtime motion test or frame-time measurement was available.

## 2026-12-20 — Overhaul Part D

- An AI coding assistant added the papercut HDB and interior materials, parallax scenery, richer SpriteKit props, puppet animation, time-of-day lighting, additive glows, rain layers, splashes, puddles, drips, lightning and ambient particles.
- The full `tools/typecheck.sh app` check passed the Package.swift and 66-source Catalyst checks with Swift Playground's SDK/plugin. The plugin printed sandbox warnings; the command exited 0.
- `tools/content_check.sh` compiled but exited 1 for the known ten missing Prologue recordings and unverified draft language. No content or verification flags were changed.
- Swift Playground, screenshots and frame-time performance were not run or measured.

## 2026-12-20 — Overhaul Part E

- An AI coding assistant added reduced-motion-safe world tap feedback, arrival markers, spring camera following, dialogue focus, clue proximity sparkles and a half-second clue-card flight. It added gentle interaction tones and used existing guarded haptics for taps, page sealing and warmth changes.
- Prologue dialogue now starts automatically, waits 1.2 seconds after its estimated audio duration, and advances only when the beat's requirements are met and the player has not interacted. Response audio gets time to finish before the follow-up line.
- `tools/typecheck.sh app` passed the Package.swift check and full 66-source Catalyst app check with Swift Playground's SDK/plugin. The plugin printed sandbox warnings; exit status was 0.
- `tools/content_check.sh` compiled and exited 1 for the known ten absent Prologue clips and unverified draft language. No content was changed or marked verified.
- Swift Playground playback, screen interaction, accessibility behavior and frame time remain untested; the user will test in app.
