# Jiak Ba? — Content (source of truth for `Content/*.swift`)

> ⚠️ **Every Hokkien entry below is a DRAFT** in everyday Singapore romanisation. Pe̍h-ōe-jī (POJ) and Hanzi are given where helpful. Spelling, tones and wording vary between families. A native Singapore Hokkien speaker (ideally the person recording) must check every line. Record **their** natural version and update this file. Claude Code: copy these into `Content/` with `verified: false`, and never add or "improve" Hokkien yourself.
> Bahasa Indonesia (`id`) and Filipino (`fil`) glosses are drafts too (`verified` = English only). Burmese (`my`) is left blank. Claude may write Burmese drafts marked unverified, but **only languages a native speaker has checked appear in the language picker at submission.** Others sit behind "More languages (draft)".

## 1. Words
Shared-word entries (`sharedMalay`) are Malay/Indonesian words Ah Ma uses. They are understood instantly and earn the "Shared word!" badge.

| id | roman | POJ | Hanzi | en | id | fil | concept | page | earClass |
|---|---|---|---|---|---|---|---|---|---|
| w_jiak | jiak | chia̍h | 食 | eat | makan | kain | eat | pg_greeting | jiak |
| w_ba | ba | pá | 飽 | full (eaten enough) | kenyang | busog | full | pg_greeting | |
| w_buay | buay | bē | 未 | …yet? / not yet | belum | hindi pa | notYet | pg_greeting (pre-revealed) | |
| w_lai | lai | lâi | 來 | come | sini / datang | halika | come | pg_people | |
| w_wa | wa | góa | 我 | I, me | saya | ako | me | pg_people | |
| w_lu | lu | lí | 汝 | you | kamu | ikaw | you | pg_people | |
| w_ti_chia | ti chia | tī chia | 佇遮 | here | di sini | nandito | here | (response only) | |
| w_kamsiah | kam siah | kám-siā | 感謝 | thank you | terima kasih | salamat | thanks | pg_kind | |
| w_kuai | kuai | koai | 乖 | good, sweet (well-behaved) | baik | mabait | goodKind | pg_kind | |
| w_ho | ho | hó | 好 | good / very | baik / sangat | mabuti / napaka | good | pg_kind | |
| w_tia | tia | thiàⁿ | 疼 | pain, hurts | sakit | masakit | pain | pg_body | tia |
| w_kha | kha | kha | 跤 | leg, foot | kaki | binti | leg | pg_body | kha |
| w_thaukak | thau kak | thâu-khak | 頭殼 | head | kepala | ulo | head | pg_body2 | |
| w_paktor | pak tor | pak-tó͘ | 腹肚 | stomach | perut | tiyan | stomach | pg_body2 | |
| w_lim | lim | lim | 啉 | drink | minum | uminom | drink | pg_kopi | |
| w_zui | zui | chúi | 水 | water | air | tubig | water | pg_needs | (lim_zui) |
| w_khun | khun | khùn | 睏 | sleep | tidur | matulog | sleep | pg_needs | khun |
| w_pangjio | pang jio | pàng-jiō | 放尿 | pee, toilet | buang air kecil | umihi | toilet | pg_needs | pang_jio |
| w_ioh | ioh | io̍h | 藥 | medicine | obat | gamot | medicine | pg_needs | |
| w_kuann | kuann | kôaⁿ | 寒 | cold | dingin | malamig | cold | pg_feel | |
| w_jua | jua | joa̍h | 熱 | hot | panas | mainit | hot | pg_feel | |
| w_kiann | kiann | kiaⁿ | 驚 | scared | takut | takot | scared | pg_feel | |
| w_ai | ai | ài | 愛 | want | mau | gusto | want | pg_home | |
| w_tng | tng | tńg | 轉 | go back | pulang | umuwi | goHome | pg_home | (tng_chu) |
| w_chu | chu | chhù | 厝 | home, house | rumah | bahay | home | pg_home | |
| w_tiam | tiam | tiàm | 店 | shop, stall | warung | tindahan | shop | pg_stall | |
| w_ti_to | ti to | tī tó | 佇佗 | where? | di mana? | nasaan? | whereQ | pg_stall | |
| w_lang | lang | lâng | 人 | people, person | orang | tao | people | pg_stall | |
| w_o | o | o͘ | 烏 | black (no milk) | hitam | itim | black | pg_kopi | |
| w_peng | peng | peng | 冰 | iced | es | may yelo | iced | pg_kopi | |
| w_lohhoh | loh hoh | lo̍h-hō͘ | 落雨 | raining | hujan | umuulan | rain | pg_time | |
| w_liao | liao | liáu | 了 | already, done | sudah | na | already | pg_time | |
| w_kopi | kopi | — | 咖啡 | coffee | kopi | kape | coffee | shared `kopi` | |
| w_kosong | kosong | — | — | no sugar ("zero") | kosong | walang asukal | noSugar | shared `kosong` | |
| w_makan | makan | — | — | eat | makan | kain | eat | shared `makan` | |
| w_sudah | sudah | — | — | already | sudah | na | already | shared `sudah` | |

**Particles** (`Token.particle`, never blurred, with an optional tooltip): `ah`, `lah`, `leh`, `hor`, `ai-yo` (ouch/oh dear), `e` (的, possessive "'s"), `bo` (無, "…or not?"), `m-bian` (毋免, "no need").

**Ear classes:** `tia, kha, jiak, lim_zui, pang_jio, khun, tng_chu, background`.

## 2. Journal pages
| id | title (en) | words | pre-revealed | decoys | where |
|---|---|---|---|---|---|
| pg_greeting | Ah Ma's Greeting | w_jiak, w_ba | w_buay | — | Prologue |
| pg_body | Body | w_tia, w_kha | — | — | Prologue (sealed via the Ear) |
| pg_kopi | Ah Ma's Kopi | w_lim, w_o, w_peng | — | hot | Ch1 |
| pg_stall | Ah Ma's Stall | w_tiam, w_ti_to, w_lang | — | home | Ch1 |
| pg_people | You and Me | w_wa, w_lu, w_lai | — | here | Daily |
| pg_kind | Kind Words | w_kamsiah, w_kuai, w_ho | — | tasty | Daily |
| pg_needs | Needs | w_zui, w_khun, w_pangjio, w_ioh | — | cold | Daily / Ch1 |
| pg_feel | Feelings | w_kuann, w_jua, w_kiann | — | happy | Daily |
| pg_home | Going Home | w_ai, w_tng, w_chu | — | shop | Daily (after Ch1) |
| pg_body2 | Head and Tummy | w_thaukak, w_paktor | — | leg | Daily |
| pg_time | Rain and Time | w_lohhoh, w_liao | — | — | Daily |

## 3. Utterances (audio ID = `<speaker>_<id>`, e.g. `ahma_u_p02`)
**Prologue**
| id | speaker | Hokkien (tokens) | translation (en) | gesture |
|---|---|---|---|---|
| u_p01 | uncleLim | Loh hoh liao! | It's started raining! | wave |
| u_p02 | ahma | Jiak ba buay? | Have you eaten? | mimeEat, patBelly |
| u_p03 | ahma | Lai! Jiak! Makan, makan! | Come! Eat! Eat, eat! | beckon, laugh |
| u_p04 | ahma | Ai-yo… tia… kha tia… | Ouch… it hurts… my leg hurts… | rubKnee |
| u_p05 | ahma | Kam siah… lu ho kuai. | Thank you… you're such a good girl. | holdHand |
| u_p06 | ahma | Wa e tiam… kway teow… | My stall… kway teow… | pointPhoto |

**Chapter 1**
| id | speaker | Hokkien | translation (en) | gesture |
|---|---|---|---|---|
| u_c01 | ahma | Wa ai lim kopi. | I want to drink coffee. | mimeDrink |
| u_c02 | ahma | Kopi-O kosong peng. | Iced black coffee, no sugar. | — |
| u_c03 | ahHuat | Kopi-O kosong peng — ho! | Iced black, no sugar, OK! | nod |
| u_c04 | ahma | Rajan! Sudah makan? | Rajan! Have you eaten? (Malay) | wave |
| u_c05 | rajan | Sudah, Ah Ma! Ho jiak! | Yes, Ah Ma! Delicious! | laugh |
| u_c06 | ahma | Wa e tiam ti to? | Where is my stall? | worriedLook |
| u_c07 | ahma | Ho jiak! Lang lai jiak! | So delicious! People came to eat! | laugh |
| u_c08 | ahma | Wa ai tng chu. | I want to go home. | worriedLook |
| u_c09 | ahma | Ho jiak! | Delicious! | nod |

Note how *ho* (good) + *jiak* (eat) composes to "delicious". The UI shows "GOOD EAT", then the translation. That's a little delight to keep.

**Daily Breakfast pool** (used in spaced-repetition review)
| id | Hokkien | translation (en) |
|---|---|---|
| u_d01 | Lu tng lai liao! | You're back! |
| u_d02 | Lu ai lim zui bo? | Do you want to drink water? |
| u_d03 | Wa kuann. | I'm cold. |
| u_d04 | Ho jua! | So hot! |
| u_d05 | Wa ai khun. | I want to sleep. |
| u_d06 | Wa ai pang jio. | I need the toilet. |
| u_d07 | Jiak ioh buay? | Have you taken your medicine yet? |
| u_d08 | Wa kiann… | I'm scared… |
| u_d09 | Wa thau kak tia. | My head hurts. |
| u_d10 | Wa pak tor tia. | My stomach hurts. |
| u_d11 | Loh hoh liao, lai! | It's raining, come (inside)! |

**English lines** (`sayPlain`, voiced by the family or left as captions only)
- **j01** Jun: "You must be Siti! Ah Ma's inside. She only speaks Hokkien… I'm not much better, sorry."
- **j02** Jun (opening Ch1): "I recorded my voice for your Talk Board last night. My Hokkien's terrible, but Ah Ma laughed, so… good sign?"
- **k01** Kak Wati (after a contradict choice): "When she's confused, arguing makes her feel alone. Ask about the memory, or gently change the activity. It helps."
- **n01** Narrator (after u_p05): "You don't know these words yet. You understand them anyway."

## 4. Talk Board responses (family voice, audio ID `fam_<id>`)
| id | Hokkien | meaning (en) | concepts |
|---|---|---|---|
| r01 | Wa buay jiak. | I haven't eaten yet. | me, notYet, eat |
| r02 | Kha tia? | Does your leg hurt? | leg, pain |
| r03 | Wa ti chia. | I'm here. | me, here |
| r04 | Lim zui. | Drink some water. | drink, water |
| r05 | Jiak ioh. | Time for your medicine. | medicine |
| r06 | Ai pang jio bo? | Do you need the toilet? | toilet |
| r07 | Ai khun bo? | Do you want to sleep? | sleep |
| r08 | Kuann bo? | Are you cold? | cold |
| r09 | M-bian kiann. | Don't be scared. | scared |
| r10 | Ah Ma, lu e tiam ho jiak bo? | Ah Ma, was the food at your stall good? (validate) | shop, tasty |
| r11 | Lai, lim kopi. | Come, drink your kopi. (redirect) | come, coffee |
| r12 | Lu e tiam bo liao. | Your stall is gone now. (contradict) | shop |
| r13 | Ho jiak! | Delicious! | tasty |
| r14 | Kam siah. | Thank you. | thanks |
| r15 | Jiak ba buay? | Have you eaten? | eat |
| r16 | Wa jiak ba liao. | I've eaten. | me, eat, already |

**Ah Ma side** (Real Life Mode pictograms that play the **helper's language**): pain, leg, head, stomach, toilet, hungry (eat), thirsty (drink + water), sleep, cold, hot, scared, lonely, happy, want to go home, call my family, thank you.

## 5. Clues
| id | moment | world object / gesture | card |
|---|---|---|---|
| cl_bowl | Prologue | steaming rice bowl on the table | eat |
| cl_belly | Prologue | Ah Ma pats her belly and smiles | full |
| cl_cup | Ch1 | Ah Ma mimes sipping | drink |
| cl_pot | Ch1 | Ah Huat's pot of black coffee | black |
| cl_icebox | Ch1 | ice box at the stall | iced |
| cl_photo | Ch1 | old photo of her stall | shop |
| cl_look | Ch1 | Ah Ma looks around, worried | whereQ |
| cl_queue | Ch1 flashback | a queue at her stall | people |

## 6. Kopi lingo (common Singapore kopitiam terms, for the Ch1 cultural note)
Kopi = coffee with condensed milk · Kopi-O = black coffee with sugar · Kopi-C = with evaporated milk and sugar · **Kosong** = no sugar (Malay for "zero") · Siew dai = less sweet · Ka dai = extra sweet · Gao = strong · Poh = weak · **Peng** = iced · Teh = tea. So *Kopi-O kosong peng* = iced black coffee, no sugar.
Cultural note card text (en): "Kopitiam orders mix Hokkien and Malay: one drink, many languages. That's Singapore."

## 7. Care tips (Kak Wati's advice)
These are paraphrased, general communication tips. **Before submitting, check them against Dementia Singapore's caregiver resources and cite them on the About screen.** Never present them as medical advice.
1. Don't argue or correct. Respond to the feeling behind the words.
2. Acknowledge the feeling and invite them to talk about what matters to them.
3. Gently redirect to something pleasant: a drink, a song, a walk.
4. Speak slowly, one idea at a time, face to face at eye level.
5. Use gestures and pictures, and give time to answer.
6. Avoid "Don't you remember?" Repeat calmly instead.

## 8. Stats (end card and About screen; keep the sources visible on the About screen)
| Claim on screen | Source |
|---|---|
| "Citizens aged 65 and above made up 21.4% of Singapore's citizen population in 2026" | National Population and Talent Division, Longevity (30 Sep 2026): https://www.population.gov.sg/our-population/population-trends/longevity/ |
| "Chinese dialects as the most frequently spoken home language declined from 23.8% in 2000 to 8.7% in 2020 among residents aged 5 and above" | IPS Working Paper 74 (May 2026), citing Department of Statistics: https://lkyspp.nus.edu.sg/docs/default-source/ips/ips-working-papers-no-74.pdf |
| "Singapore had 323,800 migrant domestic workers in June 2026" | Ministry of Manpower, Foreign Workforce Numbers: https://www.mom.gov.sg/foreign-workforce-numbers |
| "The WiSE 2023 study estimated 8.8% (about 1 in 11) of residents aged 60 and above had dementia" | Institute of Mental Health / National Healthcare Group: https://www.nhghealth.com.sg/media/public/content/Media_Release_WISE_2_28Aug2024_IMH_Final.pdf |
| "In WiSE 2023, 62.3% of people with dementia needed care most of the time; 37% of their caregivers reported care burden" | Institute of Mental Health / National Healthcare Group: https://www.nhghealth.com.sg/media/public/content/Media_Release_WISE_2_28Aug2024_IMH_Final.pdf |
| Dementia communication guidance for the care tips | HealthHub, "My elderly parent: managing dementia": https://www.healthhub.sg/programmes/mindsg/caring-for-others/my-elderly-parent-managing-dementia |
| Dementia communication guidance for the care tips | Dementia Singapore, "Redirecting the dementia brain": https://dementia.org.sg/blog/2018/08/17/redirecting-the-dementia-brain/ |

## 9. UI strings
Claude generates `Strings_UI.swift` (Begin, Real Life Mode, Seal, Not quite… listen again, Shared word!, Listen, Confirm, Not sure, is it one of these?, Nothing leaves this device, and so on). English is required; `id`/`fil` are drafts; `my` is a draft or blank. `tools/content_check.sh` writes `docs/TRANSLATION_REVIEW.md` so helpers can correct the strings in one sitting.
