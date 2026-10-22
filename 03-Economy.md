# 03 — Economy & Balancing

## Currencies & Resources
| Resource | Type | Source | Sink |
|---|---|---|---|
| **Qi** | Soft, primary | Cultivation per second | Levels, breakthroughs |
| **Spirit Stones** | Soft, main currency | Combat, salvage, dailies, selling | Forging/enhancing, shop, field plots, worker upgrades |
| **Jade** | Premium | IAP, dailies, achievements, events. An engaged free player earns **~1,300 Jade per month** (see Decisions) | Cosmetics (robe dyes, robe sets, auras, sword trails, frames), convenience (extra dungeon entry, speed-ups, the Auto-Breakthrough toggle), shop refresh, Fortune Wheel top-ups (events), event top-ups (last 3 days, capped) |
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
| Nascent Soul | **15,000,000** (was 13M) | ×125 |
| Soul Formation | **350,000,000** (was 130M) | ×625 |
| Void Breaking | **3.0 × 10⁹** (was 1.6 × 10⁹) | ×3,125 |
| Mahayana | 2.7 × 10¹⁰ | ×15,625 |
| Great Ascension | 4.6 × 10¹¹ | ×78,125 |
*NS, SF and VB were retuned on 2026-10-21 in [Balancing.xlsx](Balancing.xlsx) (Vessel Model v2 + the recommended rebirth route) so a typical player reaches Void Breaking around day 40 and the fastest around day 22 ("Resulting milestones" below). MA and GA keep their old values (M3 content, retune when built). **The spreadsheet is the source of truth.***
Later Planes restart their own BASE/REALM_RATE ladders ([content/16-Planes-Ascension](content/16-Planes-Ascension.md)).

### Qi rate
```
rate(R, L) = 1.0 × REALM_RATE[R] × 1.10^(L−1) × EXT
```
- `REALM_RATE[R]`: realm multiplier from the table above. The three short opening realms ramp up to the old ×5-per-realm curve from Foundation Establishment on.
- `1.10^(L−1)`: per-level growth. This is deliberately **below** cost growth (1.15), so each level takes a bit longer than the last, and a breakthrough feels like a big release.
- `EXT`: product of all bonuses (technique, pills, pets, fields, achievements). The pacing model uses the EXT budget from Balancing.xlsx (EXT_Budget): **MO 1.0 · QC 1.16 · QS 1.18 · FE 2.0 · GC 2.9 · NS 4.3 · SF 7.8 · VB 13.8** (updated 2026-10-21; the old "1.0 / 1.5 / 2.5 / 4.0" note no longer matched the budget).
- `EXT` now includes the **Cultivation Ground** multiplier (best unlocked Meditation Site or Training Ground: about ×1.1 / ×1.3 / ×1.5 / ×1.65 in realms 1–4). Together with accessory stats, techniques, achievements and element match, this makes up the EXT budget above (all stack multiplicatively).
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
- **Combat arts cost a % of Max Qi** (0.015–0.05% per cast since 2026-10-22, [content/06-Techniques](content/06-Techniques.md)), and monster damage is tuned as a % of the intended Max HP, so the shared pools scale naturally.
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
| Nascent Soul | 1 | 9,120,000 | 533.6 | 4.7 h | 26.5 h |
| Nascent Soul | 2 | 10,488,000 | 587.0 | 5.8 h | 32.3 h |
| Nascent Soul | 3 | 12,061,200 | 645.7 | 7.2 h | 39.5 h |
| Nascent Soul | 4 | 13,870,380 | 710.2 | 7.5 h | 47.1 h |
| Nascent Soul | 5 | 15,950,937 | 781.3 | 7.9 h | 55.0 h |
| Nascent Soul | 6 | 18,343,578 | 859.4 | 8.2 h | 63.2 h |
| Nascent Soul | 7 | 21,095,114 | 945.3 | 8.6 h | 71.9 h |
| Nascent Soul | 8 | 24,259,381 | 1,039.9 | 9.0 h | 80.9 h |
| Nascent Soul | 9 → BT | 48,518,763 | 1,143.8 | 29.5 h | 110.3 h |

Soul Formation (first life: levels ~12–23 h, peak ~75 h) and Void Breaking (levels ~12–22 h, peak ~73 h) are only reached in a later life, where the Qi multiplier divides these times (life 4 on the recommended route: ×4.28 → SF and VB levels about 3–5 h, peaks ~17 h).

### Resulting milestones (retuned 2026-10-21)
**Goal (user, 2026-10-21):** v1.0 tops out at **Void Breaking**, and the next realms ship about a month after launch. A **typical** player should reach Void Breaking around **day 40**, the **fastest** realistic player around **day 22**. The first session and day 1 stay as they were. Both follow the **recommended rebirth route** ([content/12-Rebirth](content/12-Rebirth.md)): rebirth at **GC peak → NS 5 → NS peak**, then the fourth life pushes through SF into VB.

**Two player profiles** (Balancing.xlsx, Inputs):
| Profile | Effective h/day | Split (Meditate / Train / Battle) | Extras | Qi-equivalent meditation per day |
|---|---|---|---|---|
| **Typical** | 12 (3–6 check-ins, 8 h offline cap) | 40 / 30 / 30 | No tapping, no ad boosts | 12 × 0.40 = **4.8 h** |
| **Fastest** (dedicated, free-to-play) | 14 (checks in every few hours, collects right before and after sleep) | 45 / 30 / 25 | Qi Surge ads (×2 for 2 h, 3/day): ~2 h land on Meditate → +2 h. Taps ~5 min/day at ~6 taps/s = 1,800 taps × 1 s of rate → +0.5 h | 6.3 + 2 + 0.5 = **8.8 h** |

Both profiles also pay a **gate overhead ×1.25** on Qi time (materials, failed success rolls, tribulation prep; the old notes said +20–40%). So a calendar day gives 4.8 ÷ 1.25 = **3.84 h** (typical) or 8.8 ÷ 1.25 = **7.04 h** (fastest) of first-life-equivalent Qi time. The typical player is 8.8 ÷ 4.8 = **1.83×** slower than the fastest on the same route, which is why ~40 and ~22 go together.

**The maths (Qi hours on the route):**
| Life | Rebirth at | Qi × during life | Qi h in this life | Ends at (Qi h) | Typical: ends day | Fastest: ends day |
|---|---|---|---|---|---|---|
| 1 | GC peak (GC 9) | ×1.00 | 16.0 | 16.0 | 4.2 | 2.3 |
| 2 | NS 5 | ×1.50 (+0.50) | 47.1 ÷ 1.50 = 31.4 | 47.4 | 12.3 | 6.7 |
| 3 | NS peak (NS 9) | ×2.78 (+1.28) | 80.9 ÷ 2.78 = 29.1 | 76.5 | 19.9 | 10.9 |
| 4 | — (push to VB, then MA) | ×4.28 (+1.50) | SF at 110.3 ÷ 4.28 = 25.8 → **102.3**; VB at 335.7 ÷ 4.28 = 78.4 → **155.0**; MA at 555.4 ÷ 4.28 = 129.8 → **206.3** | | SF 26.6 · VB **40.4** · MA 53.7 | SF 14.5 · VB **22.0** · MA 29.3 |

Day = Qi h on the route × 1.25 ÷ (4.8 or 8.8). Checked with pycel (`tools/balancing/verify.py`) on Balancing.xlsx.

| Milestone | First life meditation | Typical (route) | Fastest (route) |
|---|---|---|---|
| First level-up | <1 min | First session | First session |
| Reach Qi Condensation | 4 min | First session | First session |
| Reach Qi Sea | 12 min | First session | First session |
| Reach Foundation Establishment | ~32 min | Day 1 (first session) | Day 1 (first session) |
| Reach Golden Core | ~4.3 h | **Day 1** | **Day 1** (~0.6) |
| First rebirth (GC peak) | ~16 h | Day ~4 | Day ~2 |
| Reach Nascent Soul (life 2) | — | **Day ~8** | **Day ~4** |
| Reach Soul Formation (life 4) | — | **Day ~27** | **Day ~15** |
| Reach Void Breaking (life 4) | — | **Day ~40** | **Day ~22** |
| Reach Mahayana (M3, if life 4 continues) | — | Day ~54 | Day ~29 |

Without any rebirth, the typical player would need ~87 days to reach VB: rebirths are the intended path, and the Rebirth screen's advice tag nudges the route above.

### Pacing philosophy: fast start, steady later (decided)
| Phase | Pace | Where the rush comes from |
|---|---|---|
| First hour | Very fast | A level-up every 15–60 s, 3 realms in ~30 min of meditation, first sword drop, first ground unlock |
| Days 1–8 | Fast | Golden Core on day 1, the first rebirth around day 4 (2 for the fastest), Nascent Soul around day 8 (4). Breakthroughs every hour or two |
| Day 8+ | Steady | Levels take hours, realms take days, but every session has small wins: drops, crafts, perks, harvests |
| Rebirths | Spikes | Each new life replays the fast early realms at ×1.5 → ×2.8 → ×4.3 speed |

Why not faster: v1.0 ends at Void Breaking, and Mahayana ships about a month after launch. The fastest player arrives at VB around day 22 and finishes it about when Mahayana lands (~day 29); typical players reach VB around day 40. The rush comes from **reward frequency and feedback**, not from burning through realms ([01-GDD § Reward Cadence](01-GDD.md)).

**Retune 2026-10-21 (what changed):** under Vessel Model v2 the old constants put VB at ~day 29 (typical) / ~16 (fastest) once rebirths were counted; the old "VB day ~40" figure was a first-life, no-rebirth number. Target set by the user: typical ~40, fastest ~22. Changes: `BASE[NS]` 13M → **15M**, `BASE[SF]` 130M → **350M**, `BASE[VB]` 1.6B → **3.0B** (so VB lasts until Mahayana arrives, instead of being shorter than SF). FE and GC (the first session and day 1) are unchanged. MA and GA keep their old BASE (M3; retune when built).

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
| Silver Marrow | **1,100,000** (was 300,000) | ~87 h | ~94 h | Silver 2 at the first rebirth (day ~4), Silver 8 at the second (day ~12); done around the NS-peak rebirth (life 3, day ~20) · fastest Silver 8 there |
| Jade Flesh | **29,000,000** (was 4.7M) | ~357 h | ~451 h | Jade 3 at SF reach (day ~27), **done at VB reach (day ~40)** · fastest Jade 5 at VB (day ~22) |
| Golden Body | **2.9 × 10⁸** (was 77M) | ~595 h | ~1,046 h | Golden 7 at MA reach (day ~54) · fastest Jade 9 (day ~29) |
| Diamond Vajra Body | **3.2 × 10⁹** (was 840M) | ~1,094 h | ~2,139 h | MA–GA (M3) |
| Immortal Body | **2.1 × 10¹⁰** (was 5.5B) | ~1,242 h | ~3,381 h | GA and beyond (M3) |

**Design intent:** the body stage trails the Qi realm by about one step, so the player always feels "my body needs to catch up" before a tribulation. Durations exclude the time spent farming breakthrough materials. The fastest player trains less per day relative to their Qi pace, so their body trails by a bit more (Jade 5 at VB); Training more, Beast Blood and baths close the gap.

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
- **Break-even check (2026-10-21 constants):** to reach Soul Formation, pushing straight through Nascent Soul takes ~110 h of meditation; rebirthing at the Golden Core peak first takes 16 + 110 ÷ 1.5 ≈ 90 h. The first rebirth is worth it, but not free: it delays the first Nascent Soul from day ~6 to day ~8 (typical). The full route (GC peak → NS 5 → NS peak → VB) is the fastest found: skipping one of the NS rebirths costs ~2–4 days (fastest) / ~3–7 days (typical), an extra rebirth at SF 5 costs ~1–2 days, and never rebirthing more than doubles the time (VB at day ~87 typical).

### Karma (M2)
**Karma stacks by realm reached.** Each realm you reach before rebirthing adds its own Karma on top of the realms before it:
`Karma = 2 for Golden Core, then +3, +4, +5, … for each further realm reached`

**Body stages add Karma too, also stacking:** Iron Bone 1, Silver Marrow +2 (3), Jade Flesh +3 (6), Golden Body +4 (10), Diamond Vajra Body +5 (15), Immortal Body +6 (21). Total Karma per rebirth = Qi Karma + Body Karma.
so Golden Core gives 2, Nascent Soul 2+3 = **5**, Soul Formation **9**, Void Breaking **14**, Mahayana **20**, Great Ascension **27**. Spent in a perk tree. Example costs: Steady Palm, +25% tap gain (2 per rank), start new lives at Qi Sea 9 (5), +2 h offline cap (5), Bonded Weapon: your weapon ignores its realm requirement (8). Auto level-up is not a perk any more: it's the Jade-shop **Auto-Breakthrough** toggle ([05-Monetization](05-Monetization.md)). Full tree in [content/12-Rebirth](content/12-Rebirth.md).

## Spirit Stone Flow (per hour, intended)
| Realm | Income (combat + salvage) | Main sinks |
|---|---|---|
| MO–QS | ~200 | Starter gear, Pavilion Mortal swords |
| Foundation Est. | ~2,000 | Enhance +1…+5, Bronze Furnace, Iron Pickaxe, forging |
| Golden Core | ~15,000 (measured far higher, below) | Enhance +6…+10 (×2 per level), reforging, Spirit Furnace, field plots, Pavilion Earth swords |
| Nascent Soul | ~100,000 | Enhance +11…+15, pet evolution, soil |

Target: the player can afford **roughly 1 meaningful stone purchase per check-in**, through the whole life.
From SF onward, extrapolate at about **×7 per tier**. Per-kill values are in [content/03-Combat-Maps](content/03-Combat-Maps.md), tuned so about 360 kills/h reproduces this table.

**Measured (pacing bot, 2026-10-22, seeds 1–6, default combat settings):** income is much higher than the table once Golden Core farms Qilin's Rest (a T4 zone, 420 stones/kill) and boss respawns: **~50K a day in FE, ~1–3M a day in GC, ~4–11M per life** (most of it offline). Income was kept (user decision); the **recurring sinks were made to scale instead**, so stones keep mattering past day 3:

| Sink | Rule (2026-10-22) | Was | Source |
|---|---|---|---|
| Enhancement | T1 strike 60 · 100 · 160 · 260 · 420, then **×2 per level** from +6 (1,600 … 25,600 at +10), ×1.8 from +11; ×7 per tier. A T3 piece costs ~2.5M from +0 to +10 before failures (+10 strike 1.25M) | 25 … 950 at +10 (T3 piece ~140K) | [05-Equipment](content/05-Equipment.md) |
| Enhancement Transfer | 20% of the original stone cost (follows the table) | same rule | 05-Equipment |
| Reforge I | 1 Dao Pattern Stone + half the item's last enhancement strike, at least the +5 strike (T3: 20.6K → 627K at +10) | the +5 cost (T3 6,370) | 05-Equipment |
| Sword Pavilion | Mortal 100 · Spirit 600 · Earth 3,000 at T1, ×7 per tier (T3 Earth 147K) | 50 · 300 · 1,500 | 05-Equipment |
| Forging a piece | 300 × 7^(tier − 1) (T3 14,700) | 100 × 7^(tier − 1) | [08-Life-Skills](content/08-Life-Skills.md) |
| Pickaxes | 1,500 × 7^(tier − 1) (Iron 10.5K · Spirit Crystal 73.5K) | the forge price | 08-Life-Skills |
| Furnaces | Bronze 10,000 · Spirit 750,000 | 5,000 · 300,000 | [07-Alchemy](content/07-Alchemy.md) |
| Field plots | Plot 3 150,000 · plot 4 600,000 (5+ unchanged) | 60,000 · 250,000 | [10-Spirit-Fields](content/10-Spirit-Fields.md) |
| Comprehension | 100 … 6,400 per level at T1, ×7 per tier | 50 … 3,200 | [06-Techniques](content/06-Techniques.md) |
| Pet evolution | the +5 strike at the pet's tier (420 × 7^(tier − 1)) | 130 × 7^(tier − 1) | [09-Pets](content/09-Pets.md) |

Result in the bot (it enhances all 7 equipped slots cheapest-first, reforges its weakest affix with Dao Pattern Stones, keeps ~30% in reserve and saves for the next furnace, and spends down before a rebirth, which keeps 10%): **life 1 spends 93–99% of its income** and life 2, stopped right at its GC 9, 44–93% (before, seed 3: 27% and ~0%; the four enhanced pieces were done by day 3 and stones piled up to 3.6M at the first rebirth and ~4.9M at life 2's GC 9). Balances still reach 1.5–4M late in Golden Core, but as savings for the next +9/+10 strike, and at the first rebirth most pieces are still below the +10 cap (seed 3: 6 of 7), so the next life has things to buy. Jade prices are unchanged.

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
- **Free Jade (corrected 2026-10-21):** an engaged free player earns about **1,300 Jade per month**: daily quests ~25/day (+20 for all 5, +5 from the offline-gains quest) ≈ 750; Weekly Chest 80/week (30 + 50) ≈ 340; the 28-day login calendar ~300 per cycle; plus Trial Tower weekly chests and one-offs (tribulation first clears, main quest, achievements). **This is intended:** a generous free premium currency is a retention tool. It buys cosmetics and convenience only (never Qi, realms or power), so it doesn't touch the pacing above. The old line "about 1 cosmetic per month" was wrong.
- **Jade sinks (2026-10-21):** besides convenience, Jade now buys robe sets (600), auras (300), sword trails (200–400) and frames (200); during events, **Fortune Wheel** spins once free tokens run out (20 Jade each, max 30 per day = 600 Jade/day, none in BE/NL; the chase item costs at most 1,000 Jade from zero tokens) and **event top-ups** (event currency for Jade, last 3 days only, max 100 Jade/day). None of these touch Qi, realms or power, so the pacing above is unchanged. Full list in [05-Monetization](05-Monetization.md).
- **Minimum rebirth point:** Golden Core.
- **Achievements:** up to +300% Qi in total (counted in `EXT`).
- **Heaven's Favor:** +10% per rank, 3 ranks.
