# Design Decisions (formerly Open Questions)

**✅ All decided.** The user approved the recommendations, with the changes noted below (#62, #63). These answers are written into the design docs.

⭐ = worth a real look (affects feel or scope). The rest are tuning or polish defaults.

## Core gameplay
| # | Question | Recommendation |
|---|---|---|
| 1 | Cultivation "paths" (Sword / Body / Alchemy specialization)? | **Not at launch.** Revisit post-launch, possibly as an Immortal Plane feature |
| 2 | Should the character's look reflect the body stage? | **Yes.** Subtle skin sheen per body stage (copper, iron, silver, jade, gold), plus the Qi realm aura. Cheap with layered chibi art |
| 3 | ⭐ Fully auto combat, or optional manual skill timing? | **Fully auto at launch.** Idle-first. Revisit if players ask |
| 4 | Limited or unlimited bag? | **Limited but generous** (grows to 140 slots) with auto-salvage filters |
| 5 | Rebirth: full body-stage reset or drop one stage? | **Full reset** (current). The Body multiplier compensates |
| 6 | Rebirth: keep gear? | **Keep** (current). Realm requirements still apply |
| 7 | Qi overflow after a breakthrough? | **Resolved by the Vessel Model:** whatever's left in the pool after the spend stays (v2, 2026-10-21: Max has no cap, so the remainder can pay the next cost; see #83) |
| 8 | Offline combat efficiency 70%: too stingy? | **Raise to 80%.** Growth already only happens during Meditate/Train |
| 9 | Can free players earn Jade meaningfully? | **Yes:** about 1 cosmetic per month from dailies, achievements, and events |
| 10 | Minimum rebirth point: Golden Core or Nascent Soul? | **Golden Core** (current). Stacking already rewards going deeper |

## Monetization & tech
| # | Question | Recommendation |
|---|---|---|
| 11 | Remove Ads gives +5% Qi? | **No power bonus** (no pay-for-power). It auto-claims ad rewards instead (current) |
| 12 | Monthly Card or one-time VIP? | **Monthly Card** (current). Immortal Cave already acts as a one-time "VIP" purchase |
| 13 | Guest play or required sign-in? | **Guest first.** Prompt to link Apple/Google after the first breakthrough |
| 14 | Save format: JSON or SQLite? | **JSON for v1.0.** Switch only if large inventories get slow |

## Realms & tribulations
| # | Question | Recommendation |
|---|---|---|
| 15 | Can a tribulation be postponed forever? | **Yes, unlimited** (idle-friendly), with a gentle reminder |
| 16 | Heart Demon mirror at 90% of your stats? | **Yes, 90%** |
| 17 | Tribulations count as Battle (only base regen + pills)? | **Confirm yes** |
| 18 | Suggest a "refill" Routine when postponing a tribulation? | **Yes**, one tap: Train to full → Meditate to full |
| 19 | ⭐ Qi Sea unlocks nothing new. Add something? | **Yes:** Qi Sea 1 unlocks the **Pendant slot** and the Sword Pavilion's **rotating stock** |

## Body
| # | Question | Recommendation |
|---|---|---|
| 20 | Golden Bell Cover's 30% damage-reduction cap also applies in tribulations? | **Yes** |
| 21 | 60-min cap on blood bursts too generous? | **Keep.** Check in the balancing spreadsheet |
| 22 | Warm-up penalty when switching exercises? | **No.** Unneeded friction |
| 23 | Blood bursts usable mid-Battle? | **Yes** (current) |

## Combat & maps
| # | Question | Recommendation |
|---|---|---|
| 24 | ⭐ Default retreat 30% / resume 90%, or resume at 100%? | **Retreat 30% / Resume 100%.** Each Battle step starts full, and the Train step can grow max once full |
| 25 | Healing Pills auto-use outside combat? | **No.** In battle only; tap to use manually otherwise |
| 26 | Boss respawn every 10 min: too generous? | **Keep.** Tune in the balancing spreadsheet |
| 27 | Bad-luck protection on boss signature drops? | **Yes:** guaranteed by kill ≈ 2 ÷ drop rate |
| 28 | Manual "interrupt" button for bosses? | **No** at launch |
| 29 | Pet capture from zone monsters? | **No**, bosses only |

## Dungeons
| # | Question | Recommendation |
|---|---|---|
| 30 | Entries per dungeon or a shared pool? | **Per dungeon** (current, simpler) |
| 31 | Sweep needs ★★★ or ★? | **★ (one clear)**, more idle-friendly |
| 32 | Void Labyrinth paths: auto-pick by default? | **Yes**, with a setting to choose manually |
| 33 | Trial Tower offline auto-climb? | **No.** It's the competitive leaderboard, so it stays active play |
| 34 | Rebirth: keep dungeon tiers and stars? | **Reset** (current). The *Dungeon Sweeper* perk keeps sweeping |

## Equipment
| # | Question | Recommendation |
|---|---|---|
| 35 | Enhancement Transfer free or 20% cost? | **20% cost** (stone sink) |
| 36 | ⭐ Loadouts (one-tap gear sets)? | **Yes, 3 loadouts at v1.0.** Each saves sword, armor, accessories, and pill pouch, swapped with one tap |
| 37 | Named legendaries for other slots? | **Swords only** at launch |
| 38 | Gathering gear set? | **No.** The Pendant's life-skill stat covers it |
| 39 | ⭐ Should higher rarity favor more accessory stats? | **Yes, lightly:** Mortal 1–2, Spirit 1–2, Earth 1–3, Heaven 2–3, Immortal 3 (each still random within its range) |
| 40 | Auto-swap loadouts by activity? | **Yes, as a Karma perk** ("Prepared Mind") |

## Techniques
| # | Question | Recommendation |
|---|---|---|
| 41 | Element "schools" bonus? | **Yes, simple:** +10% if your method and all equipped arts share an element |
| 42 | 2nd method slot at 50%? | **Keep 50%** |
| 43 | Combat art cost: % of Max Qi or flat? | **Keep %** (scales automatically) |
| 44 | Healing arts balanced vs meditation time? | **Keep.** Tune in the closed beta |

## Alchemy
| # | Question | Recommendation |
|---|---|---|
| 45 | Pill toxicity meter? | **No.** The existing limits (1 Qi pill, 2 chance pills) are enough |
| 46 | Failure: 50% ingredient refund or "Pill Residue"? | **Pill Residue**, usable as Spirit Field fertilizer |
| 47 | Gift a Foundation Pill once by quest? | **Yes**, as a safety net |
| 48 | Ascension Pill at Alchemy 99 too steep? | **Lower to 95** |
| 49 | Daily ad for instant full HP/Qi? | **No.** It would undercut restoration pills |

## Life skills, pets, fields
| # | Question | Recommendation |
|---|---|---|
| 50 | Bigger job queue (5)? | **Karma perk only** |
| 51 | Cooking uses fuel? | **No**, fuel-free |
| 52 | Level 99 grind (~260 h on one node) too long? | **Target ~120–150 h.** Tune XP in the spreadsheet |
| 53 | Gathering "focus" toggle (main vs rare yield)? | **Yes**, simple toggle |
| 54 | Pet equipment? | **No** |
| 55 | Pet element uses Wu Xing advantage? | **Yes, +10%** |
| 56 | Pet expeditions? | **Post-launch** |
| 57 | ⭐ Unlock Spirit Fields earlier (Golden Core 1)? | **Yes.** Helps the herbs needed for the Nascent Soul gate |
| 58 | Field plot prices: scaling or fixed? | **Fixed table**, tuned in the spreadsheet |
| 59 | Event-only herbs? | **Yes**, with events (post-launch) |

## Quests, rebirth, social
| # | Question | Recommendation |
|---|---|---|
| 60 | Daily reset: local midnight or fixed server time? | **Fixed server time per region** |
| 61 | ⭐ "Watch an ad" daily quest OK? | **Remove it** to keep the "ads are always your choice" promise |
| 62 | Achievements give ~+40% Qi total: too much? | **Raise to +300% Qi total** (user decision). A long-term chase; the balancing spreadsheet must account for it inside `EXT` |
| 63 | Heaven's Favor (+30% future gains) too strong? | **Keep +10% per rank, 3 ranks (max +30%)** (user decision) |
| 64 | Stop Karma from shallow rebirths later? | **No.** Stacking already makes shallow rebirths inefficient |
| 65 | Prodigy / Foundation start: full or empty pools? | **Full pools** |
| 66 | Sect at Soul Formation too late socially? | **Keep.** Social at v1.0 = leaderboards. Friends list + gifts arrive with Sects post-launch |
| 67 | Sect boss: real-time or async? | **Async** (current) |
| 68 | Leaderboards: global, regional, or per server? | **Global + friends filter** at launch. Regional seasons later if needed |
| 69 | Battle pass at launch? | **Post-launch** |

## UI & tutorial
| # | Question | Recommendation |
|---|---|---|
| 70 | Character customization depth? | **Male or female + robe dye colours** (changed 2026-10-19; was gender, hair, face, colours) |
| 71 | Disclose the tutorial's ×3 Qi speed-up? | **Invisible** |
| 72 | 5 bottom tabs too many? | ~~Keep 5~~ **Superseded 2026-10-21:** no bottom nav; Hub side rails + Menu panel (boards F01, F66) |
| 73 | Tablet landscape? | **Not at launch** |
| 74 | Activity switcher on every tab? | ~~Top-bar chip on every tab~~ **Superseded 2026-10-21:** the activity tiles sit on Hub, Train and Battle only (boards F01, F02, F10) |
| 75 | Scripted safe failure at 4:00 too early? | **Move it** to the first natural "not enough" moment |
| 76 | Mini HP/Qi bars always on? | **Always on.** The pools are shared |

## Grounds & Planes
| # | Question | Recommendation |
|---|---|---|
| 77 | Sect-owned shared site? | **Yes, when Sects arrive** |
| 78 | Which Immortal Plane realm does the Fire & Wind Calamity gate? | **Earth Immortal → Heaven Immortal** |

## Battle screen (decided 2026-10-19, user)
| # | Question | Decision |
|---|---|---|
| 79 | When is a zone cleared? | **20 wins** clears a zone and opens the next; clearing Zone 3 unlocks the boss (locked shield until then) |
| 80 | Top bar on the Battle screen? | **None.** The fighters' nameplates and HP/Qi bars replace it |
| 82 | How is the hero animated? | **One whole image per pose + a separate sword sprite**, tweened in code. No 14-layer split |
| 81 | Zone selector on the Battle screen? | **No.** A zone progress rail at the top shows progress; zones auto-advance; farming a specific zone is chosen on the stage map. That row holds the equipped combat arts (cooldown medallions) and the boss button instead |

## Vessel Model v2 (decided 2026-10-21, user; spec `design/screens/VESSEL-V2.md`)
| # | Question | Decision |
|---|---|---|
| 83 | Does each level cap Max Qi / Max HP? | ~~Yes, Max stops at the level's cap~~ **Superseded 2026-10-21: no cap.** Max keeps growing at 25% efficiency while the pool is full. Each level/layer has a fixed **cost** paid from **current** (levels `0.8 × cap(R,L)`, gates `cap(R,9)`; [03-Economy](03-Economy.md)); current ≥ cost allows a breakthrough, so several can be **chained**. Spending lowers current only. Not enough = failure + injury (unchanged). Balancing.xlsx must be re-checked |
| 84 | Active boost while Meditating / Training? | ~~Focus / Push hold (+50% for 30 s, cooldown)~~ **Tap the cultivator:** each tap = ~~0.5 s~~ **one second of the current rate** (one interval of gain; updated 2026-10-21, see #86), max one tap per 0.1 s, no cooldown, online only. Accessibility: *Hold to auto-tap* at 5 taps/s |
| 85 | Show whether the pool covers the next breakthrough? | **No indicator anywhere** (user change, 2026-10-21): Hub shows only the Qi gauge (current / max, no HP pillar, no cost tick); Train shows the HP gauge (current / max, no cost tick, no cap line); plaques show only the destination ("→ Golden Core 5"), no glow. The cost appears only in the modals after tapping the plaque |

## Pacing & taps (decided 2026-10-21, user)
| # | Question | Decision |
|---|---|---|
| 86 | How much does one tap give? | **One interval of gain = one second of the current rate** (the rate reads "+96 Qi/s", so a tap gives +96 Qi; on Train, one second of Tempering). Max one tap per 0.1 s → ×11 the rate while tapping flat out. New Karma perk **Steady Palm** (Dao, +25% tap gain per rank, 4 ranks, 2 Karma each, no prerequisite). *Hold to auto-tap* (5 taps/s) stays |
| 87 | HP readout on the Hub? | **No.** Qi gauge only (unchanged) |
| 88 | Routine condition "until the next breakthrough is affordable"? | **No.** Affordability stays hidden everywhere |
| 89 | Auto level-up: Karma perk or shop item? | ~~Karma perk *Old Habits*~~ **Jade Shop "Auto-Breakthrough", 300 Jade, one-time, permanent toggle (kept through rebirth).** Auto-attempts levels 1–8 (Qi levels, body layers) only when current covers the cost; never gates, never tribulations; never cheaper or more likely (convenience, not power). Reincarnated Prodigy's prerequisite moves from Old Habits to Lingering Qi 2. **Confirmed 2026-10-21 (user): 300 Jade one-time, and it works offline too.** Decided |
| 90 | Pacing target for v1.0? | v1.0 tops out at **Void Breaking**; the next realms ship ~1 month after launch. **Typical** player (40/30/30, no tapping) reaches VB at **~day 40**; the **fastest** realistic player (daily, good split, recommended rebirth route, free ad boosts, a little tapping, no purchases) at **~day 22** (user, 2026-10-21; replaces the first draft of ~29 / ~53). BASE retuned: NS 13M → 15M, SF 130M → 350M, VB 1.6B → 3.0B; body stages Silver Marrow → Immortal Body retuned too. Maths in 03-Economy, model in Balancing.xlsx (verified with pycel). **Moved 2026-10-25:** ×4 refill boost on every pool refill, user chose the faster game → VB ~day 23 (typical) / ~12.5 (fastest) |
| 93 | How much free Jade? | ~~About 1 cosmetic per month~~ **~1,300 Jade/month for an engaged player** (dailies ~25/day, Weekly Chest 80/week, 28-day calendar ~300/cycle, tower chests, one-offs). Intended: generous free premium currency for retention (decided 2026-10-21) |
| 94 | Which store first? | **Google Play first**; the Apple App Store later (decided 2026-10-21) |
| 91 | Tap quests? | Daily **"Tap your cultivator 500 times"** (Spirit Stones ×S) and a new weekly **"Tap your cultivator 10,000 times"** (Spirit Stones ×5S, Qi Gathering Pill ×2, Jade ×10) |
| 95 | Cosmetics at launch? | **Five types, each with free / Jade / limited paths** (decided 2026-10-21): robe dyes (the 8), **robe sets** (Scholar of the Azure Sect 600, Crimson Phoenix Dancer 600, Ink-Wash Hermit earned at 100 tribulation wins, Opening Ceremony event-only; toggle back to the realm robe), **auras** (realm free, Awakened, Starfall 300 (was 120), Lotus Bloom 300, Thunder Crown achievement, Dawn of the Sect event-only), **sword trails** (default, Jade Ribbon 200, Golden Dragon 400, Opening Firework event-only), **portrait frames + name plates** (5, incl. Founder's event-only and Tower Lord for Trial Tower top 10). Pet skins and Hub themes M2. Cosmetic only; Jade cosmetics kept in every life; event-only items "Never returns" |
| 96 | Launch event? | **Opening of the Mountain Gate** (开山大典), 2 weeks from launch (decided 2026-10-21). Lanterns from battle, dailies and offline; event shop. Robe set + Founder's frame free for a daily player; Dawn of the Sect aura + Opening Firework trail are the wheel's chase items. Unused Lanterns → Spirit Stones |
| 97 | Loot boxes with paid currency? | ~~Never~~ **Only the event Fortune Wheel** (decided 2026-10-21): odds on the wheel and in an odds sheet before any spin; milestone track (10 / 25, chase item guaranteed at spin 50 = max 1,000 Jade from zero tokens); tokens from play, Jade only as a top-up (20 per spin, max 30 per day); no Jade spins in BE/NL; prizes never power gear, Qi, realms or Karma; random-item disclosure in the Play listing and IARC |
| 98 | Jade sinks? | Convenience items plus robe sets, auras, sword trails, frames, wheel top-ups and event top-ups (Jade for event currency, last 3 days, capped) (decided 2026-10-21) |
| 92 | Hub profile block? | The name-plate progress bar stays removed. Portrait, name and realm become **one scroll-shaped plate** (`art/ui/hub/plate_profile.svg`) |

## Already resolved (will be removed from the docs)
- Prestige layer (Rebirth is in) · body breakthrough failure (HP check, no roll) · a second Training slot (Karma perk) · healer pets (allowed) · Master Smith bonus · Qi overflow (#7) · Planes 5–10 length (shorter, with deep systems) · post-breakthrough retreat loop (Consolidating).

## Story details (decide anytime before main-quest writing)
- S1. The protagonist's past-life title (for example, "Sword Sovereign", "Heavenly Venerable").
- S2. Who ended the past life, and when it's revealed (a suggested Plane: Immortal).
- S3. A named rival in the present life? (Recommended: yes. A recurring chibi rival boss fits idle combat well.)
