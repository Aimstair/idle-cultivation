# 03 — Economy & Balancing

## Currencies & Resources
| Resource | Type | Source | Sink |
|---|---|---|---|
| **Qi** | Soft, primary | Cultivation per second | Levels, breakthroughs |
| **Spirit Stones** | Soft, main currency | Combat, salvage, dailies, selling | Forging/enhancing, shop, field plots, worker upgrades |
| **Jade** | Premium | IAP, dailies, achievements, events (free players earn about 1 cosmetic's worth per month) | Cosmetics, convenience (extra dungeon entry, field speed-up, the Auto-Breakthrough toggle), shop refresh |
| **Materials** | Crafting | Life skills, combat, dungeons | Forging, alchemy, cooking, breakthroughs |
| **Insight** | Pity counter | Failed breakthroughs | Consumed on next attempt (+5% each) |
| **Comprehension** | Technique XP | Duplicate manuals | Technique levels |
| **Tempering** | Soft, body | Active training exercise | Body layers |
| **Beast Blood** | Material | Map and dungeon bosses | Body stage breakthroughs, Tempering burst |
| **Karma** (M2) | Prestige | Rebirth | Past-Life perk tree |

Rule: **Jade must never buy Qi or realm progress directly.** It only buys convenience, cosmetics, and time on non-core timers.

## Core Formulas

### Qi per level: the Vessel Model (see [02-Systems §0](02-Systems.md))
Vessel Model v2 (decided 2026-10-21): **Max Qi has no cap.** Once the pool is full, the rate keeps raising Max at 25% efficiency, forever. `cap(R, L)` is kept, but it is now the **cost scale**: it sets the price of each breakthrough, not a ceiling. Each level's time is **refill + the growth needed to hold the next cost**:
```
work(R, L)  = BASE[R] × 1.15^(L−1)            L = 1…8   (Qi produced to clear the level)
work(R, 9)  ≈ 3 × work(R, 8)                            (realm gate)

cap(R, L)   = 0.76 × work(R, L)                L = 1…8   (cost scale of the level; no longer a Max Qi ceiling)
cap(R, 9)   = 1.6 × cap(R, 8)                            (cost scale of the peak level)

cost(R, L)  = 0.8 × cap(R, L)                  L = 1…8   (paid from current Qi to break through a level)
cost(R, 9)  = cap(R, 9)                                  (realm gate; what used to be "100% of the peak cap")

growth time = (Max needed − Max now) / (0.25 × rate)    (expansion at 25% efficiency, only while full; Max needed = the next cost)
refill time = spend / rate                              (spend = the cost just paid; spending lowers current only, Max stays)
```
A breakthrough is allowed whenever **current ≥ cost**. Because Max is uncapped, the pool can hold several costs, and breakthroughs can be **chained** (Qi 30K, costs 10K then 20K → two breakthroughs, pool empty).

**Pacing check** (a player who breaks through as soon as the pool holds the cost): total Qi produced per level ≈ the refill of the previous spend + the growth needed to hold the next cost.
- Normal level: refill of the previous cost (0.608 × work(L−1)) + growth from that cost to the next (0.608 × 0.15 × work(L−1) ÷ 0.25 ≈ 0.365 × work(L−1)) ≈ 0.97 × work(L−1) ≈ **0.85 × work(L)**.
- At the gate: refill of the level-8 cost (0.608 × work8) + growth from 0.608 to 1.216 × work8 (÷ 0.25 = 2.43 × work8) ≈ **3.0 × work(8)**. ✓
- Right after a realm jump, Max is already above the first cost (`cap(R+1,1)/1.15` > `cost(R+1,1)`), so level 1 is a pure refill.
- Players who wait longer than needed grow Max beyond the next cost, which they later spend as a chain; total Qi to reach a given level is about the same.
- **Balancing.xlsx re-checked 2026-10-21:** sheet Qi_Pacing models exactly this (break as soon as current ≥ cost), and the BASE values below were retuned on it.

After a realm breakthrough, Max Qi becomes **max(current Max, `cap(R+1, 1) / 1.15`)**, so it never shrinks, and current Qi is whatever was left after the gate cost. That's the **consolidation** refill.

**Tapping** (online only, decided 2026-10-21): each tap on the cultivator adds **one interval of gain, i.e. one second of the current rate** (the Hub shows "+96 Qi/s", so a tap gives +96 Qi; on Train, one second of Tempering). At most 10 taps/s, so a player tapping flat out gets about **×11** the rate while tapping (×6 with the *Hold to auto-tap* accessibility setting at 5 taps/s). The Karma perk **Steady Palm** adds +25% tap gain per rank (4 ranks: one tap = 2 s of rate at max). It replaces the old Focus boost (+50% for 30 s). The **typical** pacing assumes **no tapping**; the **fastest** profile assumes ~5 min of tapping a day (~1,800 taps ≈ +0.5 h of rate). Measure real tap time in playtests.

**Body uses identical formulas** with `BODY_BASE` and the Tempering rate (below).

**Times in the table are Meditation time only.** Battle drains the pools and grows nothing, so any HP/Qi spent in battle adds refill time later. See the activity split under "Resulting milestones."

`BASE` (tuned per realm, not a single multiplier, so each realm can be paced on its own):

| Realm (Mortal Plane) | BASE (Lvl 1 work) | REALM_RATE |
|---|---|---|
| Meridian Opening | 15 | ×0.6 |
| Qi Condensation | 50 | ×1 |
| Qi Sea | 250 | ×2 |
| Foundation Establishment | 12,000 | ×5 |
| Golden Core | 400,000 | ×25 |
| Nascent Soul | **20,000,000** (was 13M) | ×125 |
| Soul Formation | **550,000,000** (was 130M) | ×625 |
| Void Breaking | **4.0 × 10⁹** (was 1.6 × 10⁹) | ×3,125 |
| Mahayana | 2.7 × 10¹⁰ | ×15,625 |
| Great Ascension | 4.6 × 10¹¹ | ×78,125 |
*NS, SF and VB were retuned on 2026-10-21 in [Balancing.xlsx](Balancing.xlsx) (Vessel Model v2 + the recommended rebirth route) so the fastest player reaches Void Breaking in ~30 days and a typical one in ~53 ("Resulting milestones" below). MA and GA keep their old values (M3 content, retune when built). **The spreadsheet is the source of truth.***
Later Planes restart their own BASE/REALM_RATE ladders ([content/16-Planes-Ascension](content/16-Planes-Ascension.md)).

### Qi rate
```
rate(R, L) = 1.0 × REALM_RATE[R] × 1.10^(L−1) × EXT
```
- `REALM_RATE[R]`: realm multiplier from the table above. The three short opening realms ramp up to the old ×5-per-realm curve from Foundation Establishment on.
- `1.10^(L−1)`: per-level growth. This is deliberately **below** cost growth (1.15), so each level takes a bit longer than the last, and a breakthrough feels like a big release.
- `EXT`: product of all bonuses (technique, pills, pets, fields, achievements). The pacing table assumes a typical player at **1.0 / 1.5 / 2.5 / 4.0** in realms 1–4.
- `EXT` now includes the **Cultivation Ground** multiplier (best unlocked Meditation Site or Training Ground: about ×1.1 / ×1.3 / ×1.5 / ×1.65 in realms 1–4). Together with accessory stats and techniques, this makes up the 1.0 / 1.5 / 2.5 / 4.0 assumption. Re-check this in the balancing spreadsheet, since all three stack multiplicatively.
- `EXT` also includes **achievement bonuses: up to +300% Qi** (×4) at full completion. It's a long-term chase that ramps slowly, so the early-realm assumption barely changes, but the spreadsheet must model achievement progress over time.
- The **Rebirth multiplier** is applied on top of `EXT`. The pacing table below is for the **first life** (multiplier ×1).

### Stats
Two tracks feed stats, so neither can be skipped:

| Stat | From Qi cultivation | From Body cultivation |
|---|---|---|
| ATK | ×1.12 per level | Iron Sand Palm mastery only |
| Max Qi (pool, also spent by combat arts) | = the Qi pool (Vessel Model) | — |
| Max HP (pool, also combat HP) | — | = the HP pool (Vessel Model) |
| DEF | — | ×1.06 per layer |
| HP regen | — | = Tempering rate while HP isn't full. Potions add bursts |

- A major **Qi** breakthrough multiplies ATK by **×2.5** from Foundation Establishment on. The three short opening-realm gates (MO→QC, QC→QS, QS→FE) give **×1.35** each ([content/01-Realms](content/01-Realms.md)).
- A **Body** stage breakthrough multiplies DEF by **×1.4** (exceptions: Diamond Vajra Body ×1.6, Immortal Body ×1.8, per [content/02-Body](content/02-Body.md)). Max HP jumps to the new stage's base.
- **Combat arts cost a % of Max Qi** (3–10%), and monster damage is tuned as a % of the intended Max HP, so the shared pools scale naturally.
- **Exercise mastery** (levels 1–99): +1% of its stat per level, so a maxed exercise gives about +99%, permanently (kept through rebirth).
- Gear adds about 40–60% on top of base at the intended map tier. This makes gear matter without overriding realms.

### Combat difficulty
- Monster HP/ATK in a zone = `zoneTier × 1.18^zoneIndex`, tuned so a player at the **intended realm/level** clears zone 1 at ~95% win rate and the boss at ~60%.

## Pacing Table (Qi only, first life, realms 1–6)
Vessel Model v2, the player breaks through as soon as current Qi covers the cost (Balancing.xlsx, sheet Qi_Pacing). Times are **meditation time in the first life** (rebirth multiplier ×1); each later life divides them by its Qi multiplier. "Cost" is paid from current Qi; "Time" is the refill plus the Max growth needed to hold the cost.

| Realm | Lvl | Cost (Qi) | Qi/s | Time | Cumulative (meditation) |
|---|---|---|---|---|---|
| Meridian Opening | 1–9 → BT (realm total) | 9 → … | 0.6 → 1.3 | ~4 min | 4 min |
| Qi Condensation | 1–9 → BT (realm total) | 30 → … | 1.2 → 2.5 | ~8 min | 12 min |
| Qi Sea | 1–9 → BT (realm total) | 152 → … | 2.4 → 5.0 | ~20 min | 32 min |
| Foundation Est. | 1 | 7,296 | 9.9 | 12 min | 44 min |
| Foundation Est. | 2 | 8,390 | 10.9 | 15 min | 59 min |
| Foundation Est. | 3 | 9,649 | 12.0 | 19 min | 1.3 h |
| Foundation Est. | 4 | 11,096 | 13.2 | 19 min | 1.6 h |
| Foundation Est. | 5 | 12,761 | 14.6 | 20 min | 2.0 h |
| Foundation Est. | 6 | 14,675 | 16.0 | 21 min | 2.3 h |
| Foundation Est. | 7 | 16,876 | 17.6 | 22 min | 2.7 h |
| Foundation Est. | 8 | 19,408 | 19.4 | 23 min | 3.1 h |
| Foundation Est. | 9 → BT | 38,815 | 21.3 | 1.3 h | 4.3 h |
| Golden Core | 1 | 243,200 | 72.2 | 56 min | 5.3 h |
| Golden Core | 2 | 279,680 | 79.4 | 1.1 h | 6.4 h |
| Golden Core | 3 | 321,632 | 87.3 | 1.4 h | 7.8 h |
| Golden Core | 4 | 369,877 | 96.1 | 1.5 h | 9.3 h |
| Golden Core | 5 | 425,358 | 105.7 | 1.6 h | 10.9 h |
| Golden Core | 6 | 489,162 | 116.2 | 1.6 h | 12.5 h |
| Golden Core | 7 | 562,536 | 127.9 | 1.7 h | 14.2 h |
| Golden Core | 8 | 646,917 | 140.6 | 1.8 h | 16.0 h |
| Golden Core | 9 → BT | 1,293,834 | 154.7 | 5.8 h | 21.8 h |
| Nascent Soul | 1 | 12,160,000 | 533.6 | 6.3 h | 28.1 h |
| Nascent Soul | 2 | 13,984,000 | 587.0 | 7.7 h | 35.8 h |
| Nascent Soul | 3 | 16,081,600 | 645.7 | 9.6 h | 45.5 h |
| Nascent Soul | 4 | 18,493,840 | 710.2 | 10.1 h | 55.5 h |
| Nascent Soul | 5 | 21,267,916 | 781.3 | 10.5 h | 66.0 h |
| Nascent Soul | 6 | 24,458,103 | 859.4 | 11.0 h | 77.0 h |
| Nascent Soul | 7 | 28,126,819 | 945.3 | 11.5 h | 88.5 h |
| Nascent Soul | 8 | 32,345,842 | 1,039.9 | 12.0 h | 100.6 h |
| Nascent Soul | 9 → BT | 64,691,683 | 1,143.8 | 39.3 h | 139.8 h |

Soul Formation (first life: levels ~19–36 h, peak ~118 h) and Void Breaking (levels ~16–30 h) are only reached in a later life, where the Qi multiplier divides these times (life 4 on the recommended route: ×4.28 → SF levels 4–8 h, VB levels 4–7 h).

### Resulting milestones (retuned 2026-10-21)
**Goal (user, 2026-10-21):** v1.0 tops out at **Void Breaking**, and the next realms ship about a month after launch. The **fastest** realistic player should reach Void Breaking in **about 30 days**; a **typical** player lands later. Both follow the **recommended rebirth route** ([content/12-Rebirth](content/12-Rebirth.md)): rebirth at **GC peak → NS 5 → NS peak**, then the fourth life pushes through SF into VB.

**Two player profiles** (Balancing.xlsx, Inputs):
| Profile | Effective h/day | Split (Meditate / Train / Battle) | Extras | Qi-equivalent meditation per day |
|---|---|---|---|---|
| **Typical** | 12 (3–6 check-ins, 8 h offline cap) | 40 / 30 / 30 | No tapping, no ad boosts | 12 × 0.40 = **4.8 h** |
| **Fastest** (dedicated, free-to-play) | 14 (checks in every few hours, collects right before and after sleep) | 45 / 30 / 25 | Qi Surge ads (×2 for 2 h, 3/day): ~2 h land on Meditate → +2 h. Taps ~5 min/day at ~6 taps/s = 1,800 taps × 1 s of rate → +0.5 h | 6.3 + 2 + 0.5 = **8.8 h** |

Both profiles also pay a **gate overhead ×1.25** on Qi time (materials, failed success rolls, tribulation prep; the old notes said +20–40%). So a calendar day gives 4.8 ÷ 1.25 = **3.84 h** (typical) or 8.8 ÷ 1.25 = **7.04 h** (fastest) of first-life-equivalent Qi time. The typical player is therefore 8.8 ÷ 4.8 = **1.83×** slower than the fastest on the same route: **fastest VB ≈ day 29 → typical VB ≈ day 53**. Typical ~53 (inside the 45–60 window) was chosen because it falls straight out of the two profiles; nothing else differs between them.

**The maths (Qi hours on the route):**
| Life | Rebirth at | Qi × during life | Qi h in this life | Ends at (Qi h) | Typical: ends day | Fastest: ends day |
|---|---|---|---|---|---|---|
| 1 | GC peak (GC 9) | ×1.00 | 16.0 | 16.0 | 4.2 | 2.3 |
| 2 | NS 5 | ×1.50 (+0.50) | 55.5 ÷ 1.50 = 37.0 | 53.0 | 13.8 | 7.5 |
| 3 | NS peak (NS 9) | ×2.78 (+1.28) | 100.6 ÷ 2.78 = 36.2 | 89.2 | 23.2 | 12.7 |
| 4 | — (push to VB, then MA) | ×4.28 (+1.50) | SF at 139.8 ÷ 4.28 = 32.7 → **121.9**; VB at 494.1 ÷ 4.28 = 115.5 → **204.7**; MA at 787 ÷ 4.28 = 184 → **273.2** | | SF 31.7 · VB **53.3** · MA 71.1 | SF 17.3 · VB **29.1** · MA 38.8 |

Day = Qi h on the route × 1.25 ÷ (4.8 or 8.8).

| Milestone | First life meditation | Typical (route) | Fastest (route) |
|---|---|---|---|
| First level-up | <1 min | First session | First session |
| Reach Qi Condensation | 4 min | First session | First session |
| Reach Qi Sea | 12 min | First session | First session |
| Reach Foundation Establishment | ~32 min | Day 1 (first session) | Day 1 (first session) |
| Reach Golden Core | ~4.3 h | **Day 1** | **Day 1** (~0.6) |
| First rebirth (GC peak) | ~16 h | Day ~4 | Day ~2 |
| Reach Nascent Soul (life 2) | — | **Day ~8** | **Day ~4** |
| Reach Soul Formation (life 4) | — | **Day ~32** | **Day ~17** |
| Reach Void Breaking (life 4) | — | **Day ~53** | **Day ~29** |
| Reach Mahayana (M3, if life 4 continues) | — | Day ~71 | Day ~39 |

Without any rebirth, the typical player would need ~129 days to reach VB: rebirths are the intended path, and the Rebirth screen's advice tag nudges the route above.

### Pacing philosophy: fast start, steady later (decided)
| Phase | Pace | Where the rush comes from |
|---|---|---|
| First hour | Very fast | A level-up every 15–60 s, 3 realms in ~30 min of meditation, first sword drop, first ground unlock |
| Days 1–8 | Fast | Golden Core on day 1, the first rebirth around day 4 (2 for the fastest), Nascent Soul around day 8 (4). Breakthroughs every hour or two |
| Day 8+ | Steady | Levels take hours, realms take days, but every session has small wins: drops, crafts, perks, harvests |
| Rebirths | Spikes | Each new life replays the fast early realms at ×1.5 → ×2.8 → ×4.3 speed |

Why not faster: v1.0 ends at Void Breaking, and Mahayana ships about a month after launch. The fastest player arrives at VB around day 29, just as the next realms land; typical players get there in their second month. The rush comes from **reward frequency and feedback**, not from burning through realms ([01-GDD § Reward Cadence](01-GDD.md)).

**Retune 2026-10-21 (what changed):** under Vessel Model v2 the old constants put the fastest player at VB by ~day 16 (typical ~29) once rebirths were counted; the old "VB day ~40" figure was a first-life, no-rebirth number. To hit "fastest ≈ 30 days" the mid-game was lengthened: `BASE[NS]` 13M → **20M**, `BASE[SF]` 130M → **550M**, `BASE[VB]` 1.6B → **4.0B** (so VB lasts until MA, instead of being shorter than SF). FE and GC (the first session and day 1) are unchanged. MA and GA keep their old BASE (M3; retune when they're built).

**Notes:**
- The Qi times include no tapping for the typical player. Real tapping (each tap = 1 s of rate) and ad boosts move a player toward the fastest column.
- Breakthrough-attempt rows (BT) show one successful attempt; failed rolls, materials and tribulations are covered by the ×1.25 overhead.
- The activity split is the biggest pacing lever. Measure the real split in playtests and retune `BASE` (or the overhead) if it differs much from 40/30/30.

## Body Cultivation Pacing
Same shape as Qi (Vessel Model v2: `cost` below = **work**, the cost scale cap = 0.76 × work, layer cost = 0.8 × cap, stage gate cost = cap(S, 9); HP is the pool and Max HP has no cap), with its own constants:
```
cost(S, L)  = BODY_BASE[S] × 1.15^(L−1)       (layer 9 = ×3, then the material gate)
temper(S,L) = 1.0 × 4^S × 1.10^(L−1) × EXT_body × BodyMultiplier   (rebirth, see below)
```
`S` = 0 for Copper Skin. `EXT_body` assumes exercise and bath bonuses of 1.0 / 1.5 / 2.5 / 4.0, matching Qi.

The body **resets every life** too, so it's paced on the same rebirth route as Qi: each life's Train hours (typical 12 × 0.30 = 3.6 h/day, fastest 14 × 0.30 = 4.2 h/day) × the Body multiplier from past lives, read off the first-life stage hours below (Balancing.xlsx, Body_Pacing and Rebirth). Retuned 2026-10-21 with the Qi retune.

| Stage | BODY_BASE | Stage time (first-life Train h) | Done at (first-life Train h) | Where it lands on the route (typical · fastest) |
|---|---|---|---|---|
| Copper Skin | 400 | ~1.2 h | ~1.2 h | Done in the first session, during FE |
| Iron Bone | 12,500 | ~6.6 h | ~7.7 h | Done in Golden Core, life 1 (day ~2 · ~2) |
| Silver Marrow | **1,400,000** (was 300,000) | ~110 h | ~118 h | Silver 2 at the first rebirth, Silver 8 at the second; done around NS peak (life 3, day ~23 · fastest Silver 8) |
| Jade Flesh | **45,000,000** (was 4.7M) | ~550 h | ~670 h | Jade 3 at SF reach (day ~32), **Jade 9 at VB reach (day ~53)** · fastest Jade 6 at VB (day ~29) |
| Golden Body | **4.0 × 10⁸** (was 77M) | ~820 h | ~1,490 h | Golden 7 at MA reach (day ~71) · fastest Jade 9 (day ~39) |
| Diamond Vajra Body | **4.4 × 10⁹** (was 840M) | ~1,500 h | ~3,000 h | MA–GA (M3) |
| Immortal Body | **2.9 × 10¹⁰** (was 5.5B) | ~1,700 h | ~4,700 h | GA and beyond (M3) |

**Design intent:** the body stage trails the Qi realm by about one step, so the player always feels "my body needs to catch up" before a tribulation. Durations exclude the time spent farming breakthrough materials. The fastest player trains less per day relative to their Qi pace, so their body trails by a bit more (Jade 6 at VB); Training more, Beast Blood and baths close the gap.

## Rebirth
### Multipliers gained: Qi and Body, both stacking
Rebirth gives **two** permanent multipliers: **Qi rate** (from the Qi realm reached) and **Tempering rate** (from the body stage reached). Both **stack by realm/stage**:
- every realm or stage you **passed through** adds its full gain;
- the one you're **in** adds a partial gain based on level;
- gains from all past rebirths then add together.
```
qiGain   = Σ REALM_GAIN[r] for each realm passed  +  REALM_GAIN[R] × (0.5 + 0.5 × L / 9)
bodyGain = Σ STAGE_GAIN[s] for each stage passed  +  STAGE_GAIN[S] × (0.5 + 0.5 × layer / 9)
Qi multiplier   = 1 + Σ qiGain   over all past rebirths
Body multiplier = 1 + Σ bodyGain over all past rebirths      (replaces the old flat +10% "Body Memory")
```
REALM_GAIN starts at Golden Core, and STAGE_GAIN starts at Iron Bone (body runs about one stage behind Qi). Both double per step.

| Qi realm reached | REALM_GAIN | Qi gain at level 1 | Qi gain at peak | Body stage reached | STAGE_GAIN | Body gain at layer 1 | Body gain at peak |
|---|---|---|---|---|---|---|---|
| Golden Core | 0.5 | +0.28× | +0.50× | Iron Bone | 0.5 | +0.28× | +0.50× |
| Nascent Soul | 1 | +1.06× | +1.50× | Silver Marrow | 1 | +1.06× | +1.50× |
| Soul Formation | 2 | +2.61× | +3.50× | Jade Flesh | 2 | +2.61× | +3.50× |
| Void Breaking | 4 | +5.72× | +7.50× | Golden Body | 4 | +5.72× | +7.50× |
| Mahayana | 8 | +11.9× | +15.5× | Diamond Vajra Body | 8 | +11.9× | +15.5× |
| Great Ascension | 16 | +24.4× | +31.5× | Immortal Body | 16 | +24.4× | +31.5× |

- Lives still **add** together (they don't multiply each other), so quick rebirths can't snowball. Within one life, stacking makes every extra realm/stage worth more than everything before it combined, so going deeper always wins.
- **Body is now rewarded:** a player who rebirths at Nascent Soul peak with an Iron Bone body gets +1.5× Qi but only +0.28–0.5× Body. Training the body before rebirthing pays off.
- **Example:** first life to Golden Core peak (~16 h of meditation). Rebirth gives ×1.5 Qi. Second life reaches the same point in about 11 h, then pushes on to NS 5 (+1.28, total ×2.78); a third life to NS peak adds +1.5 (total ×4.28). That's the recommended route ([content/12-Rebirth](content/12-Rebirth.md)).
- **Balance watch:** stacking makes later lives much faster than the old rule did (for example, ×4.5 Qi after three early lives). Check the realm targets in [content/00-Registry](content/00-Registry.md) in the balancing spreadsheet, and lower `REALM_GAIN` if lives 4+ fly by.
- **Break-even check (2026-10-21 constants):** to reach Soul Formation, pushing straight through Nascent Soul takes ~140 h of meditation; rebirthing at the Golden Core peak first takes 16 + 140 ÷ 1.5 ≈ 109 h. The first rebirth is worth it, but not free: it delays the first Nascent Soul from day ~6 to day ~8 (typical). The full route (GC peak → NS 5 → NS peak → VB) is the fastest found: skipping one of the NS rebirths costs ~4 days (fastest) / ~7 days (typical), an extra rebirth at SF 5 costs only ~1–2 days, and never rebirthing costs months (VB at day ~129 typical).

### Karma (M2)
**Karma stacks by realm reached.** Each realm you reach before rebirthing adds its own Karma on top of the realms before it:
`Karma = 2 for Golden Core, then +3, +4, +5, … for each further realm reached`

**Body stages add Karma too, also stacking:** Iron Bone 1, Silver Marrow +2 (3), Jade Flesh +3 (6), Golden Body +4 (10), Diamond Vajra Body +5 (15), Immortal Body +6 (21). Total Karma per rebirth = Qi Karma + Body Karma.
so Golden Core gives 2, Nascent Soul 2+3 = **5**, Soul Formation **9**, Void Breaking **14**, Mahayana **20**, Great Ascension **27**. Spent in a perk tree. Example costs: Steady Palm, +25% tap gain (2 per rank), start new lives at Qi Sea 9 (5), +2 h offline cap (5), Bonded Weapon: your weapon ignores its realm requirement (8). Auto level-up is not a perk any more: it's the Jade-shop **Auto-Breakthrough** toggle ([05-Monetization](05-Monetization.md)). Full tree in [content/12-Rebirth](content/12-Rebirth.md).

## Spirit Stone Flow (per hour, intended)
| Realm | Income (combat + salvage) | Main sinks |
|---|---|---|
| MO–QS | ~200 | Starter gear, worker slot |
| Foundation Est. | ~2,000 | Enhance +1…+5, Mining nodes |
| Golden Core | ~15,000 | Enhance +6…+10, alchemy furnace upgrades |
| Nascent Soul | ~100,000 | Enhance +11…+15, reforging, field plots |

Target: the player can afford **roughly 1 meaningful stone purchase per check-in**.
From SF onward, extrapolate at about **×7 per tier**. Per-kill values are in [content/03-Combat-Maps](content/03-Combat-Maps.md), tuned so about 360 kills/h reproduces this table.
**Known pressure point:** fully enhancing six T2 items to +5 costs about 14.5k stones, against about 12k earned during FE. Enhancement Transfer ([content/05-Equipment](content/05-Equipment.md)) softens this. Verify it in the balancing spreadsheet.

## Offline Gains
```
offlineSeconds = min(now − lastSave, cap)          cap = 8 h (12 h with IAP)
Qi         = rate_at_logout × offlineSeconds × 1.0
Tempering  = temper_at_logout × offlineSeconds × 1.0   (mastery XP too)
Combat     = expectedKillsPerSec(currentZone) × offlineSeconds × uptime × 0.8  → batch-roll loot
             uptime = share of time spent fighting vs retreating/recovering (Vessel Model; see content/03-Combat-Maps)
Growth     = only during Meditate/Train steps, after the pool is full
LifeSkills = jobs completed = floor(offlineSeconds / jobDuration) × 1.0
```
- Levels are **not** auto-purchased offline (the player enjoys spending on return), unless the player owns the Jade-shop **Auto-Breakthrough** toggle and has it on: then levels 1–8 (Qi levels and body layers) are attempted offline too, only when current covers the cost (never gates or tribulations). The return screen doesn't say whether a breakthrough is affordable.
- Offline time is checked against a trusted time source when online (see [06-Tech](06-Tech.md)) to discourage clock cheating.

## Number Formatting
Numbers grow large past Soul Formation. Use suffixes K, M, B, T, then aa, ab… (or scientific notation as an option). The game will need a big-number type from realm 6 onward.

## Balancing Process
**The working model is [Balancing.xlsx](Balancing.xlsx)** (Inputs → EXT_Budget → Qi/Body pacing → Rebirth → Grounds economy → Checks).

1. Keep all constants in data tables (spreadsheet → exported data), never hard-coded.
2. Build a balancing spreadsheet that reproduces the formulas above, including EXT assumptions per system.
3. Playtest with a time-acceleration debug flag (×10, ×100).
4. Track the telemetry "time to realm X" against this table during the closed beta and after launch.

## Decisions
- **Qi overflow:** resolved by the Vessel Model v2. Max Qi has no cap, so nothing overflows; whatever's left in the pool after a breakthrough spend stays and can pay the next cost (chained breakthroughs).
- **Offline combat efficiency:** 80%.
- **Free Jade:** yes, about 1 cosmetic per month from dailies, achievements, and events.
- **Minimum rebirth point:** Golden Core.
- **Achievements:** up to +300% Qi in total (counted in `EXT`).
- **Heaven's Favor:** +10% per rank, 3 ranks.
