# Jiak Ba?

An offline, landscape iOS story game and family Talk Board for learning everyday Hokkien through care, context and shared memories.

## Open the app

Open [JiakBa.swiftpm](JiakBa.swiftpm) in Swift Playgrounds. The source project is copied into this repository; the iCloud original was left in place. The generated app manifest still uses the product name “My App”.

## Current asset state

The project includes the app, story, procedural diorama art, local recording tools and on-device Ear integration. This copy has no family voice recordings or trained model. Missing family voices use a captioned synthetic placeholder that is explicitly identified as babble. The Ear reports that its model is missing and makes no prediction; with an installed model, only family-model labels at 60% confidence or higher can be added to the Journal. Voice Studio supports separate Family (Hokkien) and Helper (selected language) packs stored in local Documents storage. Burmese Helper phrases are unavailable because no Myanmar translations are supplied yet.

All Hokkien lines and Indonesian and Filipino translations remain unverified drafts. Burmese text is not supplied. English is the only language marked verified. Keep consent notes with the recordings and preserve the original takes.

## Add local assets

- Process a chosen voice take with `swift tools/process_voice.swift <chosen-take> <voice-id.m4a>`; the command refuses to replace an existing output unless `--replace` is passed.
- Put consented bundled family voice files in `JiakBa.swiftpm/Resources/Voices/`. New Family and Helper Voice Studio recordings stay in local Documents storage and do not replace the bundled originals.
- Put Ear training clips under `data/ear/raw/<class>/`, held-out speakers under `data/ear/test/<class>/`, and household noise under `data/ear/noise/`. Then use `tools/slice.swift`, `tools/augment.swift` and `tools/train_ear.swift` on a Mac with Create ML.
- Keep raw audio under `recordings/`. It is excluded from Git by default.

`tools/content_check.sh` checks content references and reports missing required Prologue audio. It also regenerates `docs/TRANSLATION_REVIEW.md` for native-speaker review. Run it when you are ready to review the app; it has not been run for this handoff.

See [PROGRESS.md](PROGRESS.md), [the recording script](RECORDING_SCRIPT.md) and [the human test script](docs/USER_TEST_SCRIPT.md) for remaining setup and review.
