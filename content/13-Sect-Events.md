# 13 — Sect, Events, Leaderboards & Battle Pass

Online features. They need a backend (an open question in [06-Tech](../06-Tech.md), parked). All of them are **M3** unless tagged otherwise.

---

## 1. Sect (Guild)
**Unlock:** SF 1 (per [00-Registry](00-Registry.md)). **Size:** 30 members (raised to 50 via the Sect tech tree).
**Where:** **Menu → Sect** (board F66 shows it locked: "Locked · SF 1 · M3"). No Sect board yet.

### Joining & creating
| Action | Rules |
|---|---|
| Browse / search | List of Sects with name, level, member count, language, minimum realm |
| Join | Instant if "Open". Request if "Approval". Hidden if "Invite only" |
| Create | Requires SF 1 + Spirit Stones (large sink) **or** 500 Jade. Choose name, emblem, and motto |
| Leave | 24 h cooldown before joining another Sect. Personal Sect Merit is kept |
| Inactive members | Leaders can kick members inactive for 7+ days. Leadership passes automatically after 14 days of leader inactivity |

### Ranks
| Rank | Count | Permissions |
|---|---|---|
| Sect Master | 1 | Everything, disband, transfer |
| Elder | Up to 3 | Accept/kick, start Sect Boss, choose tech research |
| Inner Disciple | — | Full participation |
| Outer Disciple | — | New members (first 3 days): can contribute, reduced shop access |

### Contributions (earn **Sect Merit** personally + **Sect EXP** for the Sect)
| Activity | Frequency | Merit | Sect EXP |
|---|---|---|---|
| Daily sign-in | 1/day | 20 | 10 |
| Donate Spirit Stones | 3/day | 30 each | 20 each |
| Donate materials (current tier) | 3/day | 40 each | 25 each |
| Sect Boss attack | 3/day | By damage dealt | By damage dealt |
| Sect mission (shared task: "members defeat 50,000 monsters this week") | Weekly | 300 | 500 |

### Sect Shop (spend Sect Merit)
| Item | Cost | Limit |
|---|---|---|
| Manual Fragment ×5 | 200 | Weekly ×3 |
| Dao Pattern Stone | 500 | Weekly ×2 |
| Spirit Beast Egg (current tier) | 1,500 | Weekly ×1 |
| Gate pill materials (current realm) | 300 | Weekly ×2 |
| Sect cosmetic robe, emblem frame | 3,000 | One-time |
| Insight ×3 | 250 | Weekly ×1 |
| **Heaven-rarity sword** (Jian or Saber of your tier, random affixes) | 4,000 | Monthly ×1 (Sect level 10+) |

Shop tiers unlock with the **Sect level** (1–20).

### Co-op Sect Boss
- **Weekly world boss** for the Sect, rotating among the map bosses at elevated tiers (for example, Frost Qilin ×50 HP).
- Each member has **3 attacks per day**. Each attack is a 30-second simulated fight using their stats, and damage dealt is recorded.
- Shared HP bar. Damage milestones (25 / 50 / 75 / 100%) unlock a Sect-wide chest for everyone who attacked at least once.
- Personal reward is scaled by personal damage rank within the Sect.
- If the boss is killed, the next week's boss is +1 tier.

### Sect Tech Tree (researched with Sect EXP; Elders choose)
| Branch | Nodes (examples) | Max effect |
|---|---|---|
| Cultivation Hall | +Qi rate, +breakthrough chance | +10% Qi, +3% chance |
| Body Hall | +Tempering, +bath duration | +10% Tempering |
| Martial Hall | +ATK, +HP, +Sect Boss damage | +5% ATK/HP |
| Hall of Crafts | +life-skill speed, +pill success | +10% speed |
| Administration | Member cap 30 → 50, shop tiers | — |

Tech bonuses apply only **while you're a member**.

### Sect Grounds (with Sects, M3)
- Each Sect can build a **Sect-owned Meditation Site / Training Ground** shared by all members (see [15-Cultivation-Grounds](15-Cultivation-Grounds.md)). Its multiplier is upgraded with Sect EXP. Upkeep is paid from the Sect treasury, not by members.

### Friends (with Sects, M3)
- A simple **Friends list** (unlocks GC 1) arrives with the Sect update: send and receive daily gifts (small Spirit Stones or Qi pill), and a friends filter on leaderboards. At v1.0, social play is leaderboards only.

## 2. Events
All events are **opt-in**, with no exclusive *power*. Exclusive *cosmetics* and titles are fine. Unused Event Tokens convert to Spirit Stones at the end.
**Event cosmetics** (decided 2026-10-21): an event-only item carries the tag **"Never returns"** and is never sold again, in any shop, at any price. Cosmetic types and the full list: [05-Monetization](../05-Monetization.md) §Cosmetics.
**Event top-ups:** in an event's **last 3 days** only, Jade can buy event currency (20 Jade → 100 of the event currency (e.g. Lanterns), max 5 per day; tuning default), so a player who fell a little short can finish a track. Never earlier, never uncapped.
**Where:** the **Event** icon (lantern) on the Hub's right rail, with a countdown chip ("1d 13h"), and **Menu → Events** (board F66). Event shop: the **Events** tab of the Shop (board F50). No Events screen board yet.

### Opening of the Mountain Gate 开山大典 (launch event, Milestone: M2)
The first event, live for **2 weeks from launch day**. The sect gates open to the world; lanterns hang along the stairs to the Hub (in the game: two lanterns hang from the Hub's Next Goal sign while the event runs, board F01; [14-UI-Tutorial §2.1](14-UI-Tutorial.md)).
- **Launch day from Remote Config** (built 2026-11-23): `event_start_yyyymmdd` (e.g. `20270115`, from the daily reset, UTC) and `event_days` (14) in `game/tool/remote_config_template.json`. Set the start to the Google Play launch day before release; 0 (the default) gives every player two weeks from their install day (test builds). A window already started from the install day moves to the configured day and keeps its progress. Remote values apply from the next launch.
- **Currency: Lanterns** (this event's Event Tokens). Earned from **battle** (a chance on every win, more from bosses), **dailies** (each daily quest +20, all five +50) and **offline play** (+10 per offline hour, up to the offline cap). A daily player earns about **300 Lanterns a day**, ~4,000 over the event (tuning default).
- **Event shop** (Shop → Events tab): Opening Ceremony robe set, Founder's frame, Fortune Wheel tokens, materials and Spirit Stones.
- **Fortune Wheel:** the first wheel (below), with the two chase items.
- **End:** unused Lanterns convert to Spirit Stones, like every event. Unused wheel tokens convert too (each counts as 150 Lanterns).

| Exclusive | Type | How | Free for a daily player? |
|---|---|---|---|
| **Opening Ceremony** set | Robe set | Event shop, 2,000 Lanterns | **Yes** (about 7 days of dailies) |
| **Founder's frame** | Portrait frame + name plate | Event shop, 1,000 Lanterns | **Yes** |
| **Dawn of the Sect** | Aura | Fortune Wheel (chase item) | Through the milestone track (spin 50) |
| **Opening Firework trail** | Sword trail | Fortune Wheel (chase item) | Through the milestone track (spin 50 / 100) |

All four are tagged **"Never returns"**. The robe set and frame are reachable by any player who plays daily; the aura and trail are the chase items.

**Event shop (Lanterns):**
| Item | Cost | Limit |
|---|---|---|
| Opening Ceremony robe set | 2,000 | 1 |
| Founder's frame | 1,000 | 1 |
| Fortune Wheel token | 150 | 3 per day |
| Materials (current tier) | 100 | 5 per day |
| Spirit Stones ×S | 50 | 5 per day |

### Fortune Wheel (events, Milestone: M2)
The only random reward Jade can pay for. Rules from [05-Monetization](../05-Monetization.md) (Guardrails, Fortune Wheel); screen in [14-UI-Tutorial](14-UI-Tutorial.md) §2.5.
- **Tokens from play:** 1 free token per day on login, 1 for finishing all five dailies, and tokens from the event shop (150 Lanterns each, 3 per day). A daily player gets about 40 spins over the opening event (tuning default).
- **Jade top-up:** only once tokens run out. **20 Jade per spin, max 30 Jade spins per day.** **Belgium and the Netherlands: no Jade spins** (region check on the store country: the Google Play storefront from RevenueCat; until it answers, any device locale in BE or NL counts); free tokens only, and the Jade button is hidden. Event top-ups (Jade → Lanterns) stay shut there too, so Jade can't reach the wheel that way.
- **Odds first:** each segment shows its odds on the wheel; the **Odds** sheet lists every prize and its exact chance, and is reachable before the first spin.
- **Milestone track:** every spin (free or Jade) adds 1 to a bar. **10:** 500 Lanterns · **25:** 50 Jade + Spirit Stones ×5S · **50:** the chase item of your choice (Dawn of the Sect aura or Opening Firework trail) · **100:** the other one. From zero free tokens, spin 50 costs at most **1,000 Jade** (50 × 20; at least 2 days with the 30-a-day cap); both chase items at most 2,000 Jade.
- **Duplicates:** a chase item you already own lands as 1,000 Lanterns instead.
- **Prizes:** event cosmetics, event currency, materials, Spirit Stones, small Jade. **Never** power gear, Qi, realm progress or Karma.
- **Disclosure:** the Play listing and the IARC questionnaire declare "in-game purchases (includes random items)".

**Opening wheel odds** (8 segments; tuning default, must always sum to 100%):
| Prize | Chance |
|---|---|
| Dawn of the Sect aura | 0.5% |
| Opening Firework trail | 0.5% |
| Lanterns ×100 | 20% |
| Lanterns ×300 | 8% |
| Spirit Stones ×S | 25% |
| Materials (current tier) | 25% |
| Jade ×10 | 15% |
| Jade ×50 | 6% |

Later events reuse the wheel with their own chase item, prizes and odds sheet.

### Weekly (Milestone: M2)
| Day | Event | Mechanic |
|---|---|---|
| Mon–Thu | — | Normal play |
| Fri–Sun | **Secret Realm Weekend** | +1 free dungeon entry per day |
| Sat | **Abundant Harvest** | +50% life-skill output |
| Sun | **Heavenly Alignment** | +10% breakthrough chance |

### Monthly (one rotating 7-day event)
| Event | Mechanic | Rewards |
|---|---|---|
| **Beast Tide** | Special event map with waves of beasts. Kills give Event Tokens | Pet skin, Spirit Beast Egg |
| **Alchemy Contest** | Craft pills to score points. Rare pills score more | Alchemy title, furnace cosmetic |
| **Tower Rush** | Trial Tower floors give double tokens | Tower Rush title, Refining Stones (the Tower Lord frame comes from the weekly Trial Tower board, top 10) |
| **Great Fishing Festival** | Fishing ranks by rarest catch | Fishing rod cosmetic, Pearls |
| **Demon Invasion** | Sect-wide: defeat the Demon General's army (map 17 monsters at your tier) | Sect cosmetic, Sect Merit |

### Seasonal Festivals (2–3 weeks each)
| Festival | Timing | Mechanic | Exclusive rewards |
|---|---|---|---|
| **Lantern Festival** | Lunar New Year | Light lanterns (log in, defeat bosses) → token shop | "Lantern Bearer" title, red robe, legendary **Moonlight Lantern Sword** (token track) |
| **Qingming Spirit Walk** | April | Ghost Mist Forest themed map, Yin Soul Jade drops at your tier | Ghost-fire aura |
| **Dragon Boat** | June | Race event: mini-ranking by kills per hour | Dragon-boat pet skin, legendary **Riverdragon Jian** (event kill-count milestone, not ranking) |
| **Mid-Autumn Moon** | Sep–Oct | Mooncake cooking recipes, Moon Pearl fishing boost | "Moon Gazer" title, Jade Rabbit skin |
| **Winter Solstice Tribulation** | December | Special tribulation challenge (survive N lightning strikes) | Thunder aura |

## 3. Leaderboards (Milestone: M2, live at launch)
| Board | Metric | Reset | Rewards |
|---|---|---|---|
| Realm | Highest realm + level in the current life, tie-break by time | Never (all-time) + seasonal | Title frame for Top 100 |
| Power | Combat power score | Seasonal (6 weeks) | Jade, title |
| Trial Tower | Highest floor | Weekly | Jade, Tower Lord title (Top 100), **Tower Lord frame** (Top 10, kept for good) |
| Sect | Sect level + Sect Boss damage | Weekly | Sect chest |
| Rebirths | Total Qi multiplier | All-time | Cosmetic only |

**Anti-cheat:**
- **Seasonal rewards (Power board, 6-week seasons):** Top 100 → title frame + 200 Jade · Top 1,000 → 50 Jade. Rewards are cosmetic or Jade only (board F56).
- **Board layout** (board F56; the **Ranks** icon on the Hub's right rail): a scope chip (Global), tabs Realm · Power · Trial Tower, the season line with its rewards; a top-3 podium with portraits, rows #4 onward with title, realm chip and score, and the player's own row pinned at the bottom with today's change ("▲36 today").
- Leaderboard submissions only come from a **cloud-validated save**. The server checks time progression against its own clock and rejects impossible growth (for example, more Qi than the max rate × elapsed time).
- Trial Tower and Sect Boss fights are **re-simulated on the server** from the seeded RNG and stats (deterministic sim; see [06-Tech](../06-Tech.md)). *Not in the first build: see "As built" below.*
- Suspicious accounts are shadow-banned from boards. Their single-player game is unaffected.

**As built (2026-11-23, `game/tool/supabase/002_leaderboards.sql`, client `services/leaderboard.dart`):**
- **Boards:**
  - Realm: all-time, the lifetime best realm + level; ties go to whoever got there first. The seasonal Realm board comes later.
  - Power: 6-week seasons counted from `rankSeasonEpochWeek`; a season's best counts.
  - Trial Tower: weekly from Monday 00:00 UTC; the week's best floor, as on F19.
  - Sect and Rebirths boards come later. All boards are global only.
  - Each board shows the top 50 (podium + scrolling rows) and the player's own rank.
- **Validation** runs on every cloud upload (`submit_save`). The save is always stored. Its summary must follow the last accepted one, within limits taken from the balance (`lib/core/rules/leaderboard_rules.dart`):
  - a new best realm no sooner than the fastest route (`realmTargetDayFastest`) run at 2.5× speed;
  - play time no faster than the server clock;
  - combat power at most 8× a reference for the realm (measured honest play stays under 1.6×);
  - no tower floor before GC 1, and no floor whose power needs more than 3× the player's power.
- **When a check fails:** the upload is flagged. The boards keep the player's last good score, and the player sees "Checking your latest progress". The next upload is checked again against the same baseline, so a player who only played offline before signing in clears once the server clock catches up. After 3 flagged episodes the player is shadow-banned: hidden from others, but still sees a rank. Review and unban with `admin_queries.sql`.
- **Names:** the hero's name is the public name (2–16 characters: letters, spaces, ' and -, as on F63). The server checks it against a word list. A refused name shows as "Cultivator XXXX", and the player's row says "Name hidden · tap to change". Tapping your own row on F56 opens the name sheet, which renames the hero.
- **Rewards** for the Top 10 / 100 / 1,000 are not paid out automatically yet. Past weeks and seasons stay in the table; `admin_queries.sql` has the top-10 query.

**Scope at launch:** **global** boards with a friends filter (once friends exist). Regional seasonal boards come later, only if the global ones feel too crowded.

## 5. Player Marketplace (future, post-launch)
**Outline only.** Full spec when it's scheduled.
- **What:** an auction-house-style market where players list items for others to buy.
- **Currency:** **Spirit Stones only.** Jade can't be used, which avoids pay-to-win and real-money trading.
- **Tradeable:** materials (ores, herbs, bloods, Beast Cores), unbound gear and swords, Spirit Beast Eggs, seeds.
- **Not tradeable (bound):** anything bought with Jade or real money, legendary swords, quest and achievement rewards, pets once hatched.
- **Rules:**
  - A 5–10% listing tax (a Spirit Stone sink).
  - Unlocks at Golden Core (blocks throwaway bot accounts).
  - A daily listing cap.
  - Price bands per item tier, to stop "gift" trades that shift wealth between accounts.
- **Needs:** server-authoritative inventory for traded items, plus anti-bot and anti-fraud checks. The backend built for cloud save and leaderboards is the foundation.
- **Open questions:** cross-server or regional markets? Should Sect members get a private Sect market?

## 4. Battle Pass: "Path of the Season" (Milestone: M3)
- **Season length:** 6 weeks. **50 tiers.** XP comes from daily quests, events, and Trial Tower floors (not from spending).
- **Free track:** Spirit Stones, materials, Refining Stones, Jade ×300 total, 1 cosmetic.
- **Paid track ($4.99):** seasonal cosmetics (robe, aura, pet skin, title), extra materials and Jade (≈ 1,000). It must **not** include exclusive power gear, Karma, or Qi.
- The theme rotates with the current seasonal festival.
- Tier skips are purchasable with Jade (max 10 per season).

## Decisions
- The Sect stays at **SF 1**. At v1.0, social play is leaderboards. A Friends list + gifts arrive with Sects post-launch.
- Sect Bosses are **async** (attack on your own schedule).
- Leaderboards are **global** at launch (friends filter later). Regional seasons only if needed.
- Battle pass is **post-launch** (M3).
- A **Sect-owned shared ground** comes with Sects.
- **Launch event (2026-10-21):** *Opening of the Mountain Gate* (开山大典), 2 weeks from launch, Lantern currency, four "Never returns" cosmetics; robe set and frame free for daily players, aura and trail via the Fortune Wheel.
- **Fortune Wheel (2026-10-21):** odds shown before any spin, chase item guaranteed at spin 50, Jade only as a top-up (20 per spin, max 30 per day), no Jade spins in BE/NL.
