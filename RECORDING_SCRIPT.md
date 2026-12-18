# Jiak Ba? — Family Recording Script

Your family's voices are what make this game special. **Best time to record: 24–27 December.** You need about 45 minutes with Ah Ma (or another Hokkien-speaking elder) and about 30 minutes for yourself.

## 1. Ask first (consent)
Tell them what it's for: *"I'm making a game that helps helpers and grandchildren understand Hokkien. Can I record you saying some words? It stays on the iPad and in my project, and I'll put your name in the credits."*
- Get a clear yes. A short written note is best: "I agree to my voice being used in the Jiak Ba? school project. — name, date".
- If Ah Ma has dementia, also ask the family member who helps her make decisions. Keep sessions short and stop if she's tired or uncomfortable.
- Ask how they'd like to be credited: full name, "Ah Ma Tan", or initials.

## 2. How to record
- Use iPhone **Voice Memos** (Settings → Voice Memos → Audio Quality → **Lossless** if available).
- Pick a quiet room. Turn the fan, TV and aircon off for the line recordings. Hold the phone **20–30 cm** from the mouth.
- **One file per line, 3 takes in a row.** Say the line naturally, pause, then say it again.
- Rename each file to its **ID**, e.g. `u_p02.m4a`. Put the files in `recordings/raw/<speaker>/`, e.g. `recordings/raw/ahma/u_p02.m4a`.
- **Let them say it their way.** The Hokkien below is a draft. If Ah Ma says it differently, record *her* version and write the correction in the "How we say it" column. Her version is the right one.
- Take a photo of this page with the corrections, or edit the file. Claude Code will update `docs/CONTENT.md` from your notes.

## 3. Priority 1: the Prologue (must have before 28 Dec)
| ID | Who | Hokkien (draft) | Meaning | How we say it |
|---|---|---|---|---|
| u_p01 | older man (Ah Gong / uncle) | Loh hoh liao! | It's started raining! | |
| u_p02 | **Ah Ma** | Jiak ba buay? | Have you eaten? | |
| u_p03 | **Ah Ma** | Lai! Jiak! Makan, makan! | Come! Eat! Eat, eat! | |
| u_p04 | **Ah Ma** | Ai-yo… tia… kha tia… (in pain, softly, as if calling from another room) | Ouch… it hurts… my leg hurts… | |
| u_p05 | **Ah Ma** | Kam siah… lu ho kuai. (gentle) | Thank you… you're such a good girl. | |
| u_p06 | **Ah Ma** | Wa e tiam… kway teow… (sleepy, remembering) | My stall… kway teow… | |
| j01 | **you** (English, as Jun) | "You must be Siti! Ah Ma's inside. She only speaks Hokkien… I'm not much better, sorry." | — | |
| r01 | **you** (Hokkien, coached by Ah Ma) | Wa buay jiak. | I haven't eaten yet. | |
| r02 | **you** | Kha tia? | Does your leg hurt? | |
| r03 | **you** | Wa ti chia. | I'm here. | |

**Your lines (r01–r16):** ask Ah Ma to teach you each phrase, record her saying it (save it as `ahma_ref_r01.m4a`), then record yourself. These are the "family voice" lines the Talk Board plays. Your imperfect accent is fine, and it's part of the story.

**Single words, Ah Ma** (one file per word, said slowly once, then naturally): `w_jiak`, `w_ba`, `w_buay`, `w_lai`, `w_tia`, `w_kha`, `w_kamsiah`, `w_lu`, `w_ho`, `w_kuai`, `w_wa`, `w_tiam`, `w_lohhoh`, `w_liao`. These play when a player taps a blurred word.

## 4. Priority 1: "Ear" keyword samples (for the on-device model)
These train the listening model. More voices give better accuracy.
- **Keywords (one class each):**
  | Class | Say |
  |---|---|
  | `tia` | "tia" (pain) |
  | `kha` | "kha" (leg) |
  | `jiak` | "jiak" (eat) |
  | `lim_zui` | "lim zui" (drink water) |
  | `pang_jio` | "pang jio" (toilet) |
  | `khun` | "khun" (sleep) |
  | `tng_chu` | "tng chu" (go home) |
- **For each speaker:** record each keyword **10 times in one file**, about 1 s apart. Vary it: normal, soft, louder, tired, worried. Then say it **5 times inside short natural phrases** (e.g. "Ai-yo, tia ah", "Wa ai khun"). Name the file `data/ear/raw/<class>/<speaker>_1.m4a`.
- **Speakers:** at least **3**: Ah Ma plus any 2 other Hokkien-speaking elders (Ah Gong, grand-aunts, neighbours, a clan association volunteer). Add 1–2 younger speakers if you can; it helps the model generalise. Keep **one speaker's files separate** for testing (put them in `data/ear/test/<class>/`) so the accuracy you report is honest.
- **Background (very important):** record 3–5 minutes of normal home sounds: kitchen, TV drama, fan, rain, people chatting in Mandarin and English, someone saying *other* Hokkien words. Save to `data/ear/noise/` **and** `data/ear/raw/background/`.

## 5. Priority 2: Chapter 1 and the Talk Board (by 2 Jan)
| ID | Who | Hokkien (draft) | Meaning | How we say it |
|---|---|---|---|---|
| u_c01 | Ah Ma | Wa ai lim kopi. | I want to drink coffee. | |
| u_c02 | Ah Ma | Kopi-O kosong peng. | Iced black coffee, no sugar. | |
| u_c03 | older man (kopi uncle) | Kopi-O kosong peng — ho! | Iced black, no sugar, OK! | |
| u_c04 | Ah Ma | Rajan! Sudah makan? (Malay) | Rajan! Have you eaten? | |
| u_c05 | older man (Mr Rajan) | Sudah, Ah Ma! Ho jiak! | Yes, Ah Ma! Delicious! | |
| u_c06 | Ah Ma | Wa e tiam ti to? (worried) | Where is my stall? | |
| u_c07 | Ah Ma | Ho jiak! Lang lai jiak! (proud, happy) | So delicious! People came to eat! | |
| u_c08 | Ah Ma | Wa ai tng chu. (upset) | I want to go home. | |
| u_c09 | Ah Ma | Ho jiak! | Delicious! | |
| j02 | you (English) | "I recorded my voice for your Talk Board last night. My Hokkien's terrible, but Ah Ma laughed, so… good sign?" | — | |
| r04–r16 | you | see `docs/CONTENT.md` §4 | | |

Single words, Ah Ma: `w_lim`, `w_kopi`, `w_o`, `w_kosong`, `w_peng`, `w_ti_to`, `w_lang`, `w_zui`, `w_khun`, `w_pangjio`, `w_ioh`.

## 6. Priority 3: Daily Breakfast lines
Ah Ma: `u_d01`–`u_d11` (see `docs/CONTENT.md` §3). Record these if she still has energy, or on another visit.

## 7. Real memories (for the Memory Wall, optional and precious)
Ask these in whatever language is natural for her. A parent can ask in Hokkien. Record her answers as long files, e.g. `recordings/memories/2026-12-25_first-home.m4a`.
1. What did you eat when you were my age?
2. Where did you live before this flat? What was it like?
3. What was your first job?
4. Which dish do you miss that nobody cooks any more?
5. What were festivals like when you were young?
6. What do you want your grandchildren to remember?

Don't record radio, TV songs or other copyrighted music. Her own singing of a traditional folk song is lovely.

## 8. Credits sheet (fill in and keep)
| Name / how to credit | Lines recorded | Consent (date) |
|---|---|---|
| | | |

### Optional: helper-language voice pack
After a helper has reviewed the displayed translation in her own language, she can record that wording in **Real Life Mode → Voice Studio → Helper**. Select each phrase, enter her preferred credit name, and check the consent box before recording. The app keeps each take in `Documents/VoicePacks/Helper/` on that device; it does not replace or bundle the Family (Hokkien) pack. The manifest records the speaker, consent note and phrase IDs. Record only wording the speaker approves. Indonesian and Filipino entries in this kit are unverified drafts; Burmese phrases are not supplied yet, so do not record those as Burmese until a native speaker provides and checks them.

## 9. Processing (Claude Code does this; paste the prompt from KICKOFF_PROMPT.md)
1. Pick the best take per line (clear, natural, no clipping). Trim leading and trailing silence (keep 80 ms).
2. Listen to the takes and choose the clearest natural one yourself. Normalize approximately to −16 dBFS RMS (peak ≤ −1 dBFS). Use `swift tools/process_voice.swift recordings/raw/ahma/u_p02_take1.m4a ahma_u_p02.m4a`; add `--replace` only when intentionally replacing an existing processed file. The script trims silence, converts to mono AAC, and never edits the raw original. This RMS target is an approximation, not LUFS measurement.
3. Convert to AAC mono 64 kbps with `afconvert -f m4af -d aac -b 64000 -c 1 in out.m4a`.
4. Name the files `<speaker>_<ID>.m4a` (e.g. `ahma_u_p02.m4a`, `fam_r02.m4a`, `jun_j01.m4a`, `ahma_w_jiak.m4a`) and place them in `JiakBa.swiftpm/Resources/Voices/`.
5. Update `docs/CONTENT.md` and `Content/*.swift` with the "How we say it" corrections. Mark a line **verified only if you wrote that a native speaker checked it.**
6. Run `tools/content_check.sh`. The Prologue must have no missing audio.
7. **Never delete** anything in `recordings/`.
