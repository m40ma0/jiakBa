# Kickoff prompt — paste this into Claude Code at the repo root

> Before pasting, finish **Step 0** in `docs/BUILD_PLAN.md` (create the app in Swift Playground, put this kit in the repo root, run `git init`).

---

You're building **Jiak Ba?**, an offline, immersive Swift Playground game for the Asia Student App Challenge (judged on Innovation, Creativity, Social Impact and Inclusivity).

1. Read `CLAUDE.md`, then read **all of** `docs/GAME_DESIGN.md`, `docs/TECH_SPEC.md`, `docs/CONTENT.md`, `docs/BUILD_PLAN.md` and `RECORDING_SCRIPT.md`. Don't write code yet.
2. Explain it back to me so I know you understood:
   - the game in 5 bullets,
   - the 3-minute Prologue beat by beat, with timings,
   - the phase plan, with what I'll be able to test after each phase,
   - the 5 biggest technical risks and how the spec handles each one.
3. Check the environment and report:
   - Does `JiakBa.swiftpm/Package.swift` exist? Paste it back to me unchanged.
   - Is Xcode installed (`xcodebuild -version`)? Which iOS Simulators are available?
   - Is git initialised? Are there any files in `recordings/`?
4. Create `PROGRESS.md` (phase checklist, decisions, known issues, content requests) and `AI_USAGE_LOG.md`.
5. Wait for me to reply **"go"**. Then run **Phase 0** from `docs/BUILD_PLAN.md`.

Work **one phase at a time**. At the end of each phase, run the verification loop in `CLAUDE.md`, commit, and tell me exactly what to test in Swift Playground. Don't start the next phase until I say **"next"**. If anything in the docs contradicts itself, ask me rather than guessing.

---

## Prompts for later

**When Swift Playground shows errors**
> Swift Playground shows these errors (pasted below). Find the root cause, fix it without changing intended behaviour, explain the cause in one line, and add a rule to `PROGRESS.md › Swift Playground gotchas` so it doesn't happen again.
> ```
> <paste errors>
> ```

**When something looks or feels wrong**
> In the current build, <describe what you saw, e.g. "Siti's walk looks floaty" / "rain is too loud indoors">. Look at the relevant code and the spec section, propose 2 options, pick the better one, implement it, and screenshot before and after if you can.

**When I've added new family recordings**
> I've put new recordings in `recordings/raw/`. Follow `RECORDING_SCRIPT.md › Processing`: pick the best take of each line, trim silence, normalise loudness, convert to AAC .m4a with the correct IDs into `JiakBa.swiftpm/Resources/Voices/`, update the content `verified` flags **only where my notes say a native speaker checked them**, and run `tools/content_check.sh`.

**Before submitting**
> Run the full checklist in `docs/BUILD_PLAN.md › Judge-proofing and submission`. Report each item as pass, fail or can't-verify, with evidence.
