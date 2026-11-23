# 07 — Roadmap

Durations assume **one solo developer using AI for code and art**, on Flutter + Flame + Supabase. Total to launch: about **6–9 months**.

## M-1: Pre-production (now, 1–2 weeks)
- [ ] Review and sign off on design docs 01–06
- [x] Tech stack: **Flutter + Flame + Supabase** (see [06-Tech](06-Tech.md))
- [x] Art bible written ([08-Art-Bible](08-Art-Bible.md))
- [ ] Generate and approve the 3 master sheets (hero, monsters + boss, 12 icons)
- [x] Art direction: **chibi**. Make 1 mood board and 1 mock home screen
- [ ] Build the balancing spreadsheet from [03-Economy](03-Economy.md)
- [x] Wireframe all screens (superseded by the 54 final-look boards F01–F71, 2026-10-20)
- [x] Name: **Idle Cultivation**. Check app-store availability and the name's uniqueness (consider a subtitle)

## M0: Prototype (2–3 weeks)
**Goal:** prove the core loop is satisfying with placeholder art.
- [x] Cultivation: Qi bar, level up, meditation boost (to be replaced by tap to cultivate, Vessel Model v2, 2026-10-21)
- [x] Realms 1–4 (Meridian Opening → Foundation Establishment) + breakthrough (success chance, pity)
- [x] 1 map with auto-combat, 3 zones, boss, loot drops
- [x] Basic inventory + equip
- [x] Save/load + offline gains + return screen
- [x] Debug menu (time acceleration, grants)
- *Built 2026-10-19 in `game/` (also: Copper Skin body track, injuries, default routine, combat arts, audio). Waiting on playtest feedback for the exit criteria.*
- **Exit criteria:** testers voluntarily keep playing for 30+ min, and offline return feels rewarding.

## M1: Alpha (internal, 6–8 weeks)
**Goal:** a complete core loop, playable end to end by the team and a small group of testers. **Not released publicly.**
- [ ] Realms 1–5 (through Golden Core), Tribulation I boss
- [ ] 8 maps, 1 dungeon (Spirit Vein Cave)
- [ ] Gear: Sword + 3 armor slots + 3 accessories (1–3 random stats), rarities, affixes, forging/enhance, salvage
- [ ] Vessel Model: Qi/HP pools shared with combat, breakthrough spend, stacking 5-min injuries, retreat point
- [ ] Activities (Battle / Meditate / Train) + Routines
- [ ] Swords: Jian, Saber, Greatsword, Twin Swords (Flying Swords and legendaries come with later dungeons/bosses), Sword Pavilion shop
- [ ] Cultivation Grounds: 2 starter grounds + 8 from maps 1–8 (Meditation Sites / Training Grounds, min realms)
- [ ] Techniques: 1 method + 2 combat arts
- [ ] Body Cultivation: Copper Skin → Silver Marrow, 3 exercises + mastery, Medicinal Bath + Purple Cloud Bath
- [ ] Rebirth: stacking Qi + Body multipliers, preview screen, current-life/eternal save split
- [ ] Life skills: **Mining + Alchemy**, worker slots
- [ ] Tutorial (first 10 min) and unlock tips
- [ ] **Game feel pass:** breakthrough flashes, loot bursts by rarity, number tick-ups, the offline chest reveal, the rebirth jackpot animation (see 01-GDD § Reward Cadence)
- [ ] Rewarded ads (all placements) + IAP (Remove Ads, Starter Pack, Monthly Card, Jade packs), set up for **Google Play Billing** first
- [ ] **Google Play first** (decided 2026-10-21): Google Play Console account, app listing draft, internal testing track for the alpha builds. The Apple App Store comes later (M3)
- [ ] Analytics, crash reporting, Remote Config
- [ ] Local notifications
- [ ] Final art for the MVP scope, SFX + music
- [ ] Internal playtests with time acceleration. Tune pacing against [03-Economy](03-Economy.md)
- **Exit criteria:** testers enjoy the first week of play (accelerated), no progression blockers, crash-free ≥ 99%.

## M2: v1.0 Launch, the first public release (8–12 weeks after M1)
**Everything in M1 plus the list below ships together as the first launch.**
- [x] Realms 6–8 (Nascent Soul → Void Breaking), Tribulations II–IV (built 2026-11-23; VB 9 is the ceiling: "Mahayana opens in a coming update")
- [x] Pets (5+), Spirit Fields (21 pets incl. skins/forms; Spirit Fields = Farming)
- [x] Body stages Jade Flesh → Golden Body, Shadow Footwork, Lightning Tempering (+ Golden Bell Cover, Snow Lotus / Blood Ginseng baths; built 2026-11-23)
- [x] Karma and Past-Life perk tree (`content/karma.dart`; rewards reach the ledger, fixed 2026-11-23)
- [x] All 7 life skills (Fishing, Woodcutting, Farming, Cooking added; built 2026-11-23, Cooking XP doubled in the balance pass)
- [x] Dungeons 2–5, Sweep (D2–D3 built 2026-11-23; D4 Herb King's Garden and D5 Void Labyrinth built for v1.0 on 2026-11-23, with the Labyrinth's paths; see content/04-Dungeons "As built")
- [x] Daily quests, weekly chest, achievements (rows for Woodcutting, Fishing, Cooking, maps 9–17 and D2–D5 appear once that content is in the build; checked 2026-11-23)
- [x] Cloud save + backend (accounts, server-validated saves). Built 2026-11-23: `submit_save` stores every upload and validates its summary. The user applies `game/tool/supabase/USER-STEPS.md`
- [x] **Leaderboards:** realm, power, Trial Tower (server-validated, see content/13-Sect-Events "As built"). Built 2026-11-23. Later: server re-sim of tower fights, automatic reward payout
- [x] Story: opening cutscene, Memory Fragments journal, main-quest story text (realms 1–8; Fragments VI–VII and the Path chapters' story beats written 2026-11-23, for review)
- [x] Cosmetics shop: robe dyes, robe sets, auras, sword trails, portrait frames + name plates (see 05-Monetization; robe sets show as colours until their art exists); pet skins and Hub themes later in M2 (no spec yet)
- [x] **Launch event "Opening of the Mountain Gate"** (开山大典), 2 weeks from launch: Lanterns, event shop, four "Never returns" cosmetics (see content/13-Sect-Events); launch day set by Remote Config `event_start_yyyymmdd`
- [x] **Fortune Wheel** (events): odds on the wheel + odds sheet, milestone track (chase item at spin 50), Jade top-up 20/spin max 30/day, no Jade spins in BE/NL (Play storefront, else device locales); declare random items in the Play listing and IARC questionnaire (store task, still to do)
- [x] Loadouts (3 one-tap gear sets; built 2026-11-23, with Prepared Mind's auto-swap)
- [x] Character appearance presets (= the decided look: Male / Female body preset + robe dye at creation F63 and in Cosmetics F35 "Your look"; no face or hair presets, decided 2026-10-19)
- [x] Localization (5 languages: en, zh, vi, id, es; done 2026-11-23, `game/L10N.md`; every board layout-tested in each)
- [ ] Google Play store page, trailer, ASO (App Store page later)
- [ ] **Closed beta (2–4 weeks before launch):** the full v1.0 build via Google Play closed testing (TestFlight only once the iOS build exists), about 100–500 players. Checks retention, the economy, and crashes, then a final tuning pass. It's private, not a public soft launch
- [ ] Worldwide launch on **Google Play (Android) first**; the Apple App Store follows later (decided 2026-10-21)
- **Beta KPI gates to proceed to launch:** D1 ≥ 40%, D7 ≥ 15%, crash-free ≥ 99.5%.
- **Launch KPI targets:** D1 45%, D7 18%, D30 7%, ARPDAU ≥ $0.08.
- **Content at launch:** realms 1–8 (Meridian Opening → Void Breaking), reached around day 23 by a typical player and day 12.5 by the fastest (day 40 / 22 before the ×4 refill boost of 2026-10-25), on the recommended rebirth route ([03-Economy](03-Economy.md)), then VB levels and rebirth loops until Mahayana ships about a month after launch. That covers the D30 target.

## M3: Post-launch (ongoing, ~6-week update cadence)
- [ ] Sects (guilds): sect shop, co-op boss (async), Friends list + gifts, Sect-owned Meditation Site
- [ ] Pet expeditions, event-only herbs
- [ ] Tablet landscape support (later)
- [ ] **iOS release on the Apple App Store** (after the Google Play launch is stable): Apple Developer account, Sign in with Apple, StoreKit via RevenueCat, TestFlight beta
- [ ] Monthly events and a seasonal battle pass
- [ ] Realms 9–10 (Mahayana, Great Ascension), Tribulations V–VI, then **Ascension** to the Immortal Plane (first expansion). Later Planes: one per major expansion (see content/16-Planes-Ascension)
- [ ] **Player Marketplace** (future): trade materials and gear for Spirit Stones (see content/13-Sect-Events §5)
- [ ] Optional: cultivation paths (Sword / Body / Alchemy specialization)

## Risks
| Risk | Mitigation |
|---|---|
| Crowded genre (many cultivation idlers) | Lean into 7-skill depth, polish, and respectful monetization. Pick a distinctive art style |
| Pacing too fast or slow | Data-driven constants, Remote Config, headless sim, and telemetry vs the pacing table |
| Scope creep (7 skills + pets + fields…) | Strict MVP = core loop only. All skills share one framework |
| Rebirth feels like losing progress | Clear preview of gains and what's kept, projected "back to current realm in X h," celebratory animation |
| Body track feels like a chore next to Qi | No luck roll on body breakthroughs (full HP + materials), offline training, Training Grounds, Body rebirth multiplier, mastery that persists forever |
| Save corruption or loss | Versioned migrations, rotating backups, cloud save by M2 |
| Ad revenue below target | Tune placements and caps via Remote Config before adding any new ad types |

## Next Steps (for you)
1. Read docs 01–05 and `content/`, and mark anything you disagree with.
2. Answer the open questions, especially **art direction**, then pick the **tech stack**.
3. Once you say go, we start M-1 tasks (spreadsheet, wireframes) and then the M0 prototype.
