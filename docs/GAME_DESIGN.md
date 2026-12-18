# Jiak Ba? 食飽未？ — Game Design

> "Jiak ba buay?" — *Have you eaten?* It is the Hokkien greeting that really means *I care about you.*

## 1. Pitch
**Jiak Ba?** is a cosy, story-driven adventure through a living Singapore HDB estate. You play **Siti**, a migrant domestic worker on her first day caring for **Ah Ma**, 84, who speaks only Hokkien. You don't understand her, and neither does the judge holding the iPad. You learn her language the way people really do: from **context**. Steam rises from a rice bowl, she pats her belly, she rubs her knee in the night. Each word you work out **unblurs** a little more of her speech, and the soundtrack fills out as you understand more.

Everything you learn becomes a card on a **real-life Talk Board** that speaks Hokkien in **your own family's recorded voices**. An on-device **Ear**, trained on your family's speech, helps a helper understand what Ah Ma just said. The game is where you practise. The tools stay useful after the game ends.

### Why it scores on all four criteria
| Criterion | What judges see |
|---|---|
| **Innovation** | A **contextual-decipherment** mechanic applied to a *real*, fading dialect. Family-recorded voice packs replace the game's voices, so the helper learns *her own* Ah Ma's voice. An on-device Create ML "Ear" runs on bundled clips. All of it is offline and private. |
| **Creativity** | A dollhouse-style cutaway HDB block. A ride up the lift past neighbours' lives. Papercut art drawn entirely in code. A procedural Singapore soundscape (koel at dawn, the 4 pm downpour, the lift "ding"). Ah Ma's speech unblurs word by word. Red chop-seal stamps mark each word you crack. |
| **Social Impact** | It offers an offline practice and communication tool for families and a community that included 323,800 migrant domestic workers in June 2026. It gives grandchildren a reason to talk to their grandparents and record them in dialect *before it's gone*. It teaches dementia-friendly communication. |
| **Inclusivity** | You can play in English, Bahasa Indonesia, Filipino and Burmese. A no-reading path uses pictograms and voice. Every scene is playable with VoiceOver and Switch Control, with visual sound cues for Deaf players. There are no fail states, no timers and no precision gestures. The senior is a *speaker*, not a patient. |

## 2. Novelty: what exists and what's new
What already exists: quiz, flashcard and course apps for Hokkien (mostly Taiwanese or Penang); *Culture with Luma* (short quizzes teaching foreign caregivers Mandarin and Hokkien phrases); *Noun Town* (an immersive VR world, but only for major languages); i-COMM (a one-way hospital phrasebook); SUTD's *Ami* (cognitive games for seniors); physical dialect board games and escape rooms.

What Jiak Ba? adds, as far as searches show:
1. an **explorable narrative world** where a real dialect is learned **by deciphering context** (Chants-of-Sennaar-style) rather than by quizzes;
2. framed around **caregiving**, a real cross-cultural relationship between a helper and a senior;
3. in-game progress that **exports to a two-way real-life Talk Board**;
4. **family voice packs** that replace the game's voices with your real relatives';
5. an **on-device Ear** trained by the family;
6. a **Memory Wall** inside the game world that fills with real recorded family memories.

## 3. Design pillars
1. **Understanding is the reward.** There is no score. Progress shows up as speech you can now read, a warmer Ah Ma, a fuller soundtrack and a greener corridor.
2. **The world is alive.** It follows the real clock, tropical weather, and neighbours with routines. Every screen should *sound* like Singapore.
3. **Gentle, never punishing.** There are no fail states and no timers. A wrong guess earns a kind hint, never a buzzer.
4. **Real life is the endgame.** Every system feeds a tool a family can use tonight.
5. **Three minutes to fall in love.** The Prologue is the pitch.

## 4. Characters (fictional)
- **Siti Rahayu** (player, default), 27, from Wonosobo, Central Java. A warm, practical cook who misses her own grandmother, Mbah. Alternate player characters: **Joy** (Philippines, Filipino UI) and **Hnin** (Myanmar, Burmese UI). Choosing a character sets the UI language, name and palette. The story stays the same.
- **Ah Ma, Mdm Tan Gek Eng**, 84. Ran a kway teow stall in a kampong in the 1960s and moved into this flat in 1975. Widowed, with early-stage dementia. Speaks Hokkien plus a little bazaar Malay, which becomes a bridge with Siti ("makan!"). Proud, funny, sometimes frightened at night.
- **Jun Wei**, 16, Ah Ma's grandson. Speaks English and quietly feels guilty that he can't talk to his Ah Ma. He records the family voice that the Talk Board uses. Later he learns alongside Siti.
- **Kak Wati**, an experienced Indonesian helper next door. Mentor, friend, and the source of care tips. Siti meets her on Sunday, her rest day.
- **Uncle Lim**, who plays Chinese chess at the void deck every afternoon. Speaks Hokkien and teases kindly.
- **Ah Huat**, the kopi uncle at the kopitiam. Fast talker and kopi-lingo master.
- **Mr Rajan**, a retired teacher and Ah Ma's neighbour from kampong days. The two of them chat in bazaar Malay, a living piece of old Singapore.
- **Auntie Rosnah** runs the provision ("mama") shop. Malay-speaking (stretch content).

## 5. The world: Blk 88 (a fictional estate inspired by Toa Payoh)
It is drawn as a **side-view cross-section diorama**: a wide horizontal world you walk through, plus a tall HDB block cut open like a dollhouse.

```
 SKY / CLOUDS / DISTANT BLOCKS (parallax)
 ┌──────────────── HDB BLOCK 88 (cutaway, 12 floors) ───────────────┐
 │ L12 … L8   neighbours' units (animated vignettes, lit at night)  │
 │ L7  [Corridor: shoe rack · plants · laundry poles] [#07-88 Ah Ma's flat:
 │      Kitchen | Living room (altar, TV, photo / Memory Wall) | Bedroom | Toilet door]
 │ L6 … L2   vignettes                                              │
 │ L1  VOID DECK: letterboxes · chess table · bench · LIFT ▲▼       │
 └──────────────────────────────────────────────────────────────────┘
 [Bus stop]─[Rain tree]─[Covered walkway]─[VOID DECK]─[Playground*]─[KOPITIAM "Ah Huat Kopi"]─[Mama shop*]─[Wet market*]
                                                                    (* = stretch)
```

**MVP zones:** bus stop and covered walkway; void deck; lift (a cinematic ride from L1 to L7); L7 corridor; Ah Ma's flat (4 rooms); the kopitiam with 4 stalls (kopi, chicken rice, chwee kueh, char kway teow). Tables carry tissue-packet "chope" markers, and there are ceiling fans and a tray-return station.
**Stretch zones:** playground (an original dragon-inspired design), mama shop, wet market, polyclinic.

## 6. Core mechanics

### 6.1 Moving through the world
- **Tap anywhere to walk there.** A pathfinder routes Siti across floors through doors, the corridor and the lift. Tap a person or object and she walks over and interacts.
- Keyboard (arrow keys or A/D, Space or Enter to interact) and game controllers are supported.
- **Go-to menu** (inside the phone's Map app, and in the VoiceOver Explore panel) lists destinations: "Kitchen", "Void deck", "Kopitiam". Choosing one makes Siti walk there. Movement never needs precision.
- The camera follows smoothly, leans ahead in the walking direction and pushes in for conversations. With Reduce Motion on, it cuts instead.

### 6.2 Listening and clues
When someone speaks Hokkien, their speech bubble shows **blurred tokens**, the romanised words rendered in a wobbly blur. Tap a token to hear that word on its own (from an isolated-word recording). The scene offers **clues**: glowing objects (a steaming bowl), gestures (Ah Ma patting her belly, rubbing her knee), the environment (rain), and other people's reactions. Tapping a clue sends a **meaning card** (a pictogram plus a word in the player's language) flying into the card tray.

### 6.3 The Decipher Journal (Siti's red notebook)
- Words are grouped into **pages** of 2–4 related words, such as "Ah Ma's greeting", "Body" or "Needs".
- Drag cards onto word slots, or tap a word and then a card, which is the accessible path. Then press **Seal**.
- If every slot is right, a **red chop seal** stamps the page: a wood "thunk", a pentatonic pluck chord and a soft haptic. Those words are now known everywhere in the game.
- If a slot is wrong, Siti says "Not quite… listen again," and the game doesn't reveal which one. After 2 tries it gently highlights one correct pair. After 4, it offers "Show me". No penalty, ever.
- One decoy card per page (from page 2 onwards) keeps it a puzzle without making it a test.

### 6.4 Unblurring speech
Each Hokkien token is rendered according to the player's knowledge:
- **Unknown:** romanisation, blurred, tappable.
- **Known:** the meaning in the player's language, bold, with the romanisation small above it (like ruby text) and optional Hanzi.
- **Particle** (ah, lah, leh, hor, ai-yo): plain small text, never blurred.
- When every non-particle word is known, a **natural translation** fades in under the bubble.

Over hours of play, Ah Ma's speech goes from fog to full sentences. That *is* the progression.

### 6.5 Speaking back: the Talk Board
Siti's phone has the **Talk Board**: a grid of the cards she has learned plus response phrases. Compose 1–3 cards and press play. The game plays the Hokkien phrase in the **active voice pack**: the family's recording if there is one, otherwise the bundled default, otherwise the babble fallback. Ah Ma reacts with an animation, her reply and a change in Warmth. Responses come from `CONTENT.md › Responses`. The board shows each phrase's romanisation large so the player can try saying it aloud.

### 6.6 The Ear (Listen for Ah Ma)
This app on Siti's phone runs the **real on-device sound classifier** (Create ML, through SoundAnalysis) on a sound clip. In story moments the clip is a bundled recording of Ah Ma. The screen shows a waveform, analysis windows sweeping across it, and the **top labels with their real confidence values**, for example "tia (pain) 0.87". Confirming a result adds the card. Apple's built-in sound classifier also flags non-speech cues such as **cough, crying and laughter**. In Real Life Mode the Ear can listen live, after a clear permission explanation. If confidence is below 0.6, it says "Not sure. Is it one of these?" and shows the top 3. It must be honest.

### 6.7 Warmth (Ah Ma's lantern)
A small red lantern in the HUD glows brighter as the relationship grows. Warmth rises when you understand Ah Ma, answer well, keep her company and make kind care choices. It **never drops below zero and never blocks progress**. It unlocks Ah Ma's memories and makes the music fuller.

### 6.8 Care choices (dementia-friendly communication)
At key moments Siti picks a response:
- **Validate** ("Tell me about your stall")
- **Redirect** ("Let's finish your kopi first")
- **Contradict** ("Your stall closed long ago")

Validating and redirecting calm Ah Ma and can unlock memories. Contradicting isn't punished, but Ah Ma becomes upset and confused, and later Kak Wati gently explains why arguing makes a person feel unheard. Tips are in `CONTENT.md › Care tips`.

### 6.9 Shared words (the bazaar Malay bridge)
Old Singapore spoke bazaar Malay, so Ah Ma knows words that Siti (Indonesian) and Joy and Hnin (from Ah Ma's usage) understand: *makan* (eat), *minum* (drink), *sakit* (sick, pain), *pulang* (go home), *kopi*, *kosong*. Siti (Indonesian) understands them at once; Joy and Hnin learn them quickly because Singaporeans use them everywhere. When one comes up, it's instantly understood, with a small "Shared word!" badge. It's a moment of connection, and historically true.

### 6.10 Memories
Some moments unlock a **memory**: a 5–15 second flashback in a sepia, watercolour-tinted variant of the art style, voiced by Ah Ma, for example her 1960s kway teow stall. Memories appear as **photo frames on the Memory Wall** in her living room. In Real Life Mode, families add *real* memories (an audio recording plus an optional photo), and those frames also appear on the in-game wall. The game world fills with your family.

## 7. The Prologue: the 3-minute judge path (timed)
Rules: the player gets agency within 10 seconds. There are no permission prompts. Every beat advances with a tap and then auto-advances after a pause. A quiet "Skip" chevron sits on each beat. Target 2:40–3:00 for a first-time player. Line IDs refer to `CONTENT.md`.

| Time | Beat | What happens |
|---|---|---|
| 0:00–0:08 | **Title** | Rain runs down a window over the night-lit block. Title "Jiak Ba?", subtitle "食飽未？ · Have you eaten?". Language picker (English · Bahasa Indonesia · Filipino · မြန်မာ). Headphones icon: "Best with sound". Buttons **Begin** and **Real Life Mode**. |
| 0:08–0:30 | **Arrival** | Dusk storm. Siti, with umbrella and suitcase, steps off the bus. Caption: "Siti, 27, from Central Java. First day in Singapore." Hint: "Tap anywhere to walk." She walks under the rain tree into the covered walkway, and the rain muffles as she reaches shelter. At the void deck Uncle Lim looks up from his chess: **u_p01** "Loh hoh liao!" in blurred tokens. That plants curiosity. Tap the lift. |
| 0:30–0:42 | **Lift ride** | "Ding." The camera rides up the cutaway past neighbours' lives: L2 a kid doing homework, L3 a family dinner, L4 an auntie watching getai on TV, L5 an old couple dancing to the radio, L6 a cat on a window ledge. "Ding", L7. |
| 0:42–0:55 | **Meeting** | The corridor: laundry poles, potted plants, a shoe rack. Jun opens the gate, **j01** (English): "You must be Siti! Ah Ma's inside. She only speaks Hokkien… I'm not much better, sorry." Ah Ma sits at the table, steam rising from the bowls. |
| 0:55–1:35 | **First words** | Ah Ma: **u_p02** "Jiak ba buay?", three blurred tokens. Hint: "You don't understand Ah Ma… yet. Look for clues." The steaming rice bowl glows (card EAT), and Ah Ma pats her belly and smiles (card FULL). Tap both, and the Journal page **"Ah Ma's Greeting"** opens. Drag EAT onto *jiak* and FULL onto *ba*; *buay* is pre-revealed as "…yet?". **Seal**: chop "THUNK". The bubble re-renders as "EAT FULL …yet?", then the natural translation fades in: "Have you eaten?" A note follows: "In Hokkien families, this is how you say *I care about you.*" The Talk Board slides up with 2 cards. Tap **r01** "Wa buay jiak" (I haven't eaten), played in Jun's recorded voice. Ah Ma laughs and pushes a bowl over: **u_p03** "Lai! Jiak! Makan, makan!" *Jiak* now shows as EAT, and *makan* triggers the **Shared word!** badge. The lantern glows. |
| 1:35–2:15 | **Night call** | Fade to night: moonlight, fan hum, distant thunder, insects. From the bedroom, panned left with an on-screen sound ripple: **u_p04** "Ai-yo… tia… kha tia…". The phone buzzes and the **Ear** opens. Press **Listen**: the clip plays, analysis windows sweep the waveform, and the real model shows *tia* (pain) and *kha* (leg) with confidences. Tap **Confirm**, and the page "Body" seals with both words. Tap the bedroom door: Siti walks in and finds Ah Ma rubbing her knee. |
| 2:15–2:40 | **Speaking back** | The Talk Board shows [Leg hurts?] [I'm here] [Water] [Medicine]. Tap **r02** "Kha tia?" then **r03** "Wa ti chia." It plays in Jun's voice, with the badge "Voice: Jun (grandson)". Ah Ma calms, takes Siti's hand: **u_p05** "Kam siah… lu ho kuai." These words are still blurred, but a warm-heart gesture icon appears. Caption: "You don't know these words yet. You understand them anyway." |
| 2:40–3:00 | **Memory and dawn** | Half asleep, Ah Ma points at a faded photo: **u_p06** "Wa e tiam… kway teow…". A 6-second sepia flashback shows young Ah Ma at her 1960s stall with wok fire. *Memory unlocked: Ah Ma's stall.* Cut to dawn: sunrise sweeps across the estate, taichi aunties, Uncle Lim setting up chess. **End card**: "In 2026, 21.4% of Singapore citizens were 65 or older. Chinese dialects were the main home language for 8.7% of residents in 2020, down from 23.8% in 2000." Then: "Jiak Ba? turns the words families need into a world to learn in, and a Talk Board for real life, in their family's voices." Sources are linked in About. Buttons **Continue: Chapter 1** and **Real Life Mode**. |

## 8. Chapters
**MVP: Chapter 1 "Kopi-O Kosong Peng" (10–15 min).** Morning at Ah Huat's kopitiam.
1. Ah Ma (u_c01–u_c02) wants her usual. She says it in kopi lingo, and Siti must work out *lim*, *kopi*, *o*, *kosong* and *peng*, then **build the order** at the stall from cards. A wrong order gets a kind, funny reaction (Ah Huat: "Kopi-C? Ah Ma always drink kopi-O one leh!") and a retry.
2. Chope a table with a tissue packet. A cultural note card explains the custom.
3. Mr Rajan joins. He and Ah Ma chat in bazaar Malay (u_c04–u_c05), and Siti understands *"Sudah makan?"* completely: **Shared words**.
4. The dementia moment: Ah Ma looks around, worried: **u_c06** "Wa e tiam ti to?" (Where's my stall?). This is a care choice (§6.8). Validating leads to **u_c07** and the memory "Ah Ma's stall, 1968".
5. The chapter ends with Ah Ma teaching Siti **"Ho jiak!"** (delicious). Unlocks Daily Breakfast and the corridor garden.

**Stretch chapters (after submission, for the 23 Jan showcase and SSC 2027):**
- Ch2 *Wet Market Morning*: numbers, bargaining, Auntie Rosnah, fish and vegetable names.
- Ch3 *The Polyclinic*: body, medicine and timing; Siti interprets for the nurse; a medicine routine.
- Ch4 *Rain at the Void Deck*: kampong memories, and the 1979 Speak Mandarin Campaign told gently and factually ("the language that left"). Jun becomes playable.
- Ch5 *Reunion Dinner* (CNY, 6 Feb 2027): the whole family together, and Siti bridges Ah Ma and Jun. The finale is Jun saying "Ah Ma, jiak ba buay?" himself.

## 9. Retention: why people keep it
1. **Daily Breakfast with Ah Ma (1–3 min a day).** Each new real day there is a short morning scene. Ah Ma asks 3–5 due words, woven into natural dialogue (Leitner spaced repetition), plus 1 new word. The streak is **diegetic**: a stack of kopi cups on the kitchen shelf ("Breakfasts with Ah Ma: 7"). Missing a day costs nothing; Ah Ma just says "Lu tng lai liao!" (You're back!).
2. **The corridor garden grows from real life.** Each day offers one *Real-Life Challenge* card ("Say 'Jiak ba buay?' to an elder today", "Use the Talk Board once with your Ah Ma", "Record one memory"). Marking it done (honour system) plants or grows a pot in the L7 corridor. The garden is how the game shows real conversations.
3. **The Memory Wall fills with your family.** Real recordings appear as frames in Ah Ma's in-game living room.
4. **The world follows the real clock.** Breakfast light in the morning, the 4 pm storm, corridor lights at night. Festival dressing appears on real dates (CNY red lanterns and oranges from late January 2027).
5. **Collections.** Sealed pages (chop stamps), dishes tasted at the kopitiam (with their Hokkien names), and neighbours' stories (3 small stories per NPC, unlocked by visits).

## 10. Real Life Mode (the tool)
Real Life Mode is reachable from the title screen and from Siti's phone. Its UI is big, calm and senior-friendly.
- **Talk Board, two-sided.**
  - *Helper side:* cards in the helper's language. Tapping one plays Hokkien from the active voice pack and shows the romanisation large.
  - **Flip to Ah Ma:** giant pictograms with optional Chinese characters. Tapping one plays the helper-language phrase, either recorded by the helper herself (the symmetrical voice pack) or through AVSpeechSynthesizer if that language has a voice installed.
  - Both sides have Repeat, Slow, Favourites and categories (Body, Needs, Feelings, People, Food, Places).
- **Ear:** live listening (mic, after an explanation) or analysis of a recording. It shows honest confidences.
- **Voice Studio:** record any line in the active pack, with record, play, re-record and a "who is speaking" tag. Packs can be "Family (Hokkien)" and "Helper (own language)".
- **Memory Wall:** record a memory with an optional photo from PhotosPicker, which needs no permission. Memories stay on the device.
- **Phrase list:** searchable, with romanisation, Hanzi and meanings, printable via the share sheet.
- A privacy line on every screen: "Nothing leaves this device."

## 11. Accessibility and inclusivity spec
- **VoiceOver.** The SpriteKit world is mirrored by the **Explore panel**: buttons for nearby people, objects and clues, plus destinations. Dialogue tokens read out as known meanings, or as "unknown word, spelled j-i-a-k". Every card has a label and a hint. The Journal has a non-drag path (select a word, then a card).
- **Switch Control and keyboard:** all actions are SwiftUI buttons, with focus order defined.
- **Dynamic Type** up to accessibility sizes, plus an in-app text-size slider. Layouts reflow.
- **Hearing:** captions are always available for every voiced line. **Visual sound cues**, edge ripples pointing toward a sound's source, label it ("Ah Ma calling, bedroom"). The thunder, lift ding and Ear events all have visual equivalents.
- **Vision:** high-contrast mode (bolder outlines, darker text plates) and a colour-blind-safe palette. State is never shown by colour alone; icons and labels always accompany it.
- **Motion:** with Reduce Motion, camera moves cut instead of pan, there's no screen shake and less parallax, and lightning becomes a gentle darkening with no flash.
- **Cognitive:** one instruction at a time. The phone's Journal recaps goals ("Ah Ma wants her kopi"). There are hints, no timers and no fail states.
- **Literacy:** a no-reading path where every card has a pictogram and every UI action has an icon and spoken audio. Read-aloud uses an installed voice where one exists.
- **Languages:** the UI comes in English, Bahasa Indonesia, Filipino and Burmese, with non-English strings flagged until a native speaker verifies them. Chinese, Malay and Tamil for the family side are a stretch goal.
- **Motor:** targets of at least 60 pt (88 pt on the Talk Board). No swipes, long-presses or simultaneous touches are required.

## 12. Art direction: "papercut diorama"
Every image is drawn **in code** with Core Graphics into textures (see TECH_SPEC §7). The style uses flat shapes, a consistent 2 px ink outline, one soft multiply shadow tone, a subtle paper-grain overlay and rounded corners. The camera is side-on and the world feels like a dollhouse cross-section with depth from parallax.

**Palette**
| Use | Hex |
|---|---|
| HDB walls | cream `#F3E9D2`, mint `#BFE3D0`, peach `#F6C9A8`, butter `#F7E3A1`, sky `#BFD9EE` |
| Trim, railings, grilles | teal `#2F7F7A`, rust `#B5523B` |
| Kopitiam tiles | green `#3E8E5E`, white `#F4F1EA` |
| Terrazzo floor | base `#CFC8BD`, flecks `#8C8377` |
| Wood / rattan | `#8A5A3B` / `#C89B5E` |
| Accent red (lantern, seal, ang pao) | `#C8342B` |
| Ink outline | `#2B2A33` |
| Skin tones | `#F1C9A5`, `#D9A47A`, `#A9714B` |
| Night | sky `#1E2240`, sodium lamp `#F2A65A`, fluorescent `#E8F4FF` |
| Storm | `#6F7A86` |

**Characters.** Chibi proportions: about 96 pt tall, with a 40 pt head. Each is a puppet of separate parts (head, hair, torso, two arms, two legs, shadow) animated procedurally. While walking, legs swing ±18°, arms swing ±14° in opposition, and the body bobs 3 pt. At idle, the body breathes (1.5% scale), eyes blink every 3–6 s, and the mouth flaps to the voice's audio level. Ah Ma has a samfu top, short permed grey hair and a walking stick. Siti has a hijab (optional per character), an apron and a phone in her pocket.

**Signature visuals:** the cutaway lift ride; laundry poles with swaying shirts; corridor potted plants (the garden); steam from kopi cups and bowls; a red chop seal with the word's Hanzi; window lights flicking on across the block at dusk; puddles and roof drips after rain.

**Lighting by time of day:** sky gradient plus a multiply tint and additive lamp glows. Keyframes at 06:00 dawn, 08:00 morning, 12:00 noon, 17:30 golden hour, 19:00 dusk and 21:00 night.

## 13. Audio direction: Singapore you can hear
All ambience is **synthesised in code** (recipes in TECH_SPEC §9), and the voices are real recordings.
- **Beds:** tropical rain (with an indoor-muffled variant), thunder, dusk insects, the dawn **Asian koel** (its rising call that repeats and climbs), ceiling-fan hum, kopitiam murmur with cup clinks and wok-hei bursts, distant traffic.
- **One-shots:** the lift "ding", footsteps per surface (tile, concrete, wet), the chop-seal "thunk", soft UI clicks, gate creak.
- **Music:** generative plucked-string (Karplus–Strong) phrases on a Chinese pentatonic scale, sparse and quiet. Warmth adds a second voice and a soft pad, so the soundtrack fills out as you understand more.
- **Voices:** Ah Ma and the family's lines are **real Hokkien recordings** (RECORDING_SCRIPT.md). Lines not yet recorded use a gentle babble synth pitched per character, with captions shown. Babble is never presented as real Hokkien.
- Mix: voices sit 6 dB above everything; ambience ducks under dialogue; indoors, outdoor beds are low-passed.

## 14. Tone and representation
- Warm, specific and funny without punching down. Write characters, not stereotypes.
- Siti is skilled, has a rest day, friends, a family at home and her own opinions. The family treats her with respect. The game doesn't depict abuse; it's about the language gap, not exploitation.
- Ah Ma is a person first: a former hawker with a sharp sense of humour. Dementia moments are brief, accurate and gentle.
- History (kampongs, resettlement, the Speak Mandarin Campaign) is stated factually and without blame.
- Before submitting, show the build to at least one helper and one dialect-speaking senior, and fold their feedback in (BUILD_PLAN.md, Phase 10).
