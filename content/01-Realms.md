# Content 01 — Realms & Tribulations

Uses names from [00-Registry](00-Registry.md). Formulas: [03-Economy](../03-Economy.md). Systems: [02-Systems §1–2](../02-Systems.md).

These are the 10 realms of the **Mortal Plane**, the launch ladder. Later Planes (Immortal → Primordial, 55 more realms) are reached through **Ascension**: see [16-Planes-Ascension](16-Planes-Ascension.md).

## Level Structure (all realms)
| Levels | Stage name | Display example |
|---|---|---|
| 1–3 | Early | "Golden Core · Early · Layer 2" |
| 4–6 | Middle | "Golden Core · Middle · Layer 5" |
| 7–8 | Late | "Golden Core · Late · Layer 8" |
| 9 | Peak (the breakthrough attempt) | "Golden Core · Peak" |

All levels follow the **Vessel Model** ([02-Systems §0](../02-Systems.md)):
- Qi refills at the full rate and grows **only while Meditating** ([02-Systems §0b](../02-Systems.md)).
- During any other activity, Qi still **base-regenerates at 10% of the normal rate**, but base regen never grows Max Qi.
- Where you meditate matters. Each **Meditation Site** multiplies the Qi rate: ×1.00 at the Humble Hut, up to ×3.60, and ×4.50 at Summit of Heaven. New sites unlock from combat-map boss clears ([15-Cultivation-Grounds](15-Cultivation-Grounds.md)).
- Qi refills the pool first. Max Qi grows only while the pool is full, with **no cap**: Max Qi keeps growing at every level.
- **Tap to cultivate:** while Meditating, each tap on the cultivator adds one second of the current Qi rate (at "+96 Qi/s", a tap gives +96 Qi), max one tap per 0.1 s; online only. The Karma perk *Steady Palm* adds +25% per rank.

**Breaking through:**
- Each level has a fixed **cost** in Qi ([03-Economy](../03-Economy.md)), paid from **current** Qi; Max Qi stays. You may break through whenever current Qi ≥ cost, so a large pool can **chain** several breakthroughs in a row. The game doesn't show whether the pool is enough: the cost is revealed only after tapping the Breakthrough plaque.
- **Levels 1→8:** breaking through **spends the level's cost** (`0.8 × cap(R,L)`). There's no success roll: with enough Qi, it always succeeds. With too little, it fails, Qi is drained, and the cultivator gets **Qi Deviation** ([02-Systems §1b](../02-Systems.md)).
- **Level 9 → next realm** is the **Breakthrough**. It needs **current Qi ≥ the gate cost** (`cap(R,9)`, ×1.6 a normal level's scale); a full pool is no longer required.
  - From QS → FE onward, it also needs a gate pill and passes a success roll.
  - From GC onward, it's followed by a **Heavenly Tribulation**.
  - The two opening gates (MO → QC, QC → QS) are tutorial gates: the gate cost in Qi only, with no pill and no roll.
- After entering a new realm, Max Qi jumps to the new realm's base, and current Qi is whatever was left after the gate cost. The **consolidation refill** that follows is a refill period before growth resumes.

## Realm Overview
| # | Realm | Qi rate × (REALM_RATE) | ATK × | Base BT chance | Reach (typical) | Reach (fastest) | Milestone |
|---|---|---|---|---|---|---|---|
| 1 | Meridian Opening | 0.6 | 1 | — | Start | Start | M0 |
| 2 | Qi Condensation | 1 | 1.35 | — (no roll) | First session, ~4 min of meditation | First session | M0 |
| 3 | Qi Sea | 2 | 1.85 | — (no roll) | First session, ~12 min of meditation | First session | M0 |
| 4 | Foundation Establishment | 5 | 2.5 | 80% | Day 1, ~19 min of meditation (~1–2 h of play) | Day 1 | M0 |
| 5 | Golden Core | 25 | 6.25 | 65% | Day 1 (~0.7; ~2.7 h of meditation) | Day 1 (~0.4) | M1 |
| 6 | Nascent Soul | 125 | 15.6 | 55% | Day ~4.5 (life 2) | Day ~2.5 | M2 (v1.0) |
| 7 | Soul Formation | 625 | 39 | 50% | Day ~14.6 (life 4) | Day ~8 | M2 (v1.0) |
| 8 | Void Breaking | 3,125 | 98 | 45% | **Day ~23** (life 4) | **Day ~12.5** | M2 (top of v1.0) |
| 9 | Mahayana | 15,625 | 244 | 40% | Day ~31 | Day ~17 | M3 |
| 10 | Great Ascension | 78,125 | 610 | 35% | Day ~110 (target) | Day ~60 (target) | M3 |
| → | **Ascension** (Immortal Plane) | new Plane ladder | — | 30% | Day ~180 (target) | Day ~100 (target) | M3+ |

- "Base BT chance" is the chance of breaking **into** that realm.
- ATK multipliers are cumulative. Each opening-realm breakthrough gives ×1.35; from FE onward, each major breakthrough gives ×2.5.
- "Reach" counts the **recommended rebirth route** (rebirth at GC peak → NS 5 → NS peak, then push to VB; [12-Rebirth](12-Rebirth.md)). **Typical** = 40/30/30 Meditate/Train/Battle split, ~12 effective h/day, no tapping; **fastest** = a dedicated free player (more check-ins, 45% Meditate, free Qi Surge ads, a little tapping), about 1.83× the typical pace. Maths in [03-Economy → Resulting milestones](../03-Economy.md) (retuned 2026-10-21). MA–Ascension (M3) days are targets: MA and GA keep their old cost curve until they're built.
- **Max Qi** is the Qi pool, so it isn't listed as a multiplier. It has no cap; the cost of each level comes from the cost scale `cap(R, L)` in [03-Economy](../03-Economy.md).
- **Max HP** comes only from Body Cultivation ([02-Body](02-Body.md)).
- Max Qi is also the combat Qi pool: combat arts spend it.

### Breakthrough chance modifiers
| Source | Bonus |
|---|---|
| Gate pill (required) | Included in base |
| Insight stacks (from failures) | +5% each |
| Insight Pill | +15% |
| Rewarded ad | +10% (1 per attempt) |
| Each completed body stage | +2% |
| Karma perk *Dao Heart* | +5% per rank |
| Accessory affix *+Breakthrough chance* | +1–3% |
| Cap | 100% |

### Breakthrough attempt, step by step
| Step | Check | If it fails |
|---|---|---|
| 1. Pool check | Current Qi ≥ gate cost | **Fail:** Qi drops to 0 and the cultivator gets **Qi Deviation** (one stack: ×0.8 Qi rate, −5% ATK, 5 min; stacks are unlimited). The gate pill is **kept**. The modal first shows "Qi 296K · cost 462K", warns "Not enough Qi — this attempt will fail" and asks for confirmation |
| 2. Success roll (from QS → FE) | Base chance + modifiers above | **Fail:** 50% of the cost is spent, the gate pill is kept, the chance pills are spent (decided 2026-10-21), **no injury**, +1 Insight stack. Refill and retry |
| 3. Success | — | The gate pill is consumed and the gate cost is spent from current Qi. From GC onward a **Heavenly Tribulation** follows. Max Qi jumps to the new realm's base only after the tribulation is cleared (or right away before GC) |

Normal levels (1→8) use only step 1, against the level cost (`0.8 × cap`). The two tutorial gates (MO → QC, QC → QS) use only step 1, against the gate cost (`cap(R,9)`).

---

## Realm Details

### 1. Meridian Opening (开脉)
*"Heaven-and-earth Qi forces its way into meridians that have never carried it before."*
- **Unlocks:**
  - L1: Qi Cultivation, tap to cultivate, Mining, Inventory, and the Battle and Meditate activities.
  - L5: Combat & Maps, Equipment, Sword Pavilion.
- **Gate out:** the gate cost in Qi only (tutorial gate). No pill, no roll, no tribulation.
- **Visual:** a mortal in plain clothes. Faint white threads trace the meridians while meditating.
- **Pacing:** about 20–30 s per level. The realm takes ~4 min of meditation. All times are **meditation time** (first life). Battle adds none and drains the pool (see [03-Economy](../03-Economy.md)).

### 2. Qi Condensation (凝气)
*"The threads thicken into droplets. Qi begins to gather instead of slipping away."*
- **Unlocks:**
  - L1: Body Cultivation and the **Train** activity.
  - L5: Alchemy (first big recipe: the Foundation Pill).
- **Gate out:** the gate cost in Qi only (tutorial gate).
- **Visual:** grey disciple robe. White wisps swirl around the body.
- **Pacing:** ~30–50 s per level, ~8 min total.

### 3. Qi Sea (气海)
*"Droplets become a lake within your dantian. For the first time, it is deep enough to drown in."*
- **Unlocks:** the **Pendant** accessory slot and the Sword Pavilion's **rotating stock**. The rest of the realm is spent preparing the Foundation Pill (Mining, Map 2 Bandit Pass, Alchemy).
- **Gate out:** Foundation Pill (Alchemy 5). No tribulation.
- **Visual:** a soft blue swirl at the dantian while meditating.
- **Pacing:** 1–2 min per level, ~20 min total.

### 4. Foundation Establishment (筑基)
*"Your Qi condenses into a liquid sea. Your dao foundation is laid."*
- **Unlocks:** Routines, Forging, Woodcutting, 2nd worker slot, Dungeon 1 (Spirit Vein Cave), Daily Quests, combat art slot 2.
- **Gate out:** Golden Core Pill (Alchemy 20) → **Tribulation I**.
- **Visual:** pale blue aura, outer-disciple robe, a sword appears on the back.
- **Pacing:** levels take 12–23 min each (level 1 is the consolidation refill), and the peak ~1.3 h. Realm total ~4 h of meditation.

### 5. Golden Core (金丹)
*"The Qi sea compresses into a golden core that hums within your dantian."*
- **Unlocks:** Rebirth, Heavenly Tribulations, Trial Tower, Fishing, Cooking, Spirit Fields + Farming, Dungeon 2, Achievements.
- **Gate out:** Nascent Pill (Alchemy 35) → **Tribulation II**.
- **Visual:** a golden orb glows at the dantian. Inner-disciple robe, and the aura turns gold.
- **Pacing:** ~1–1.8 h per level and ~6 h for the peak, ~17 h of meditation total (first life). Most players rebirth at the Golden Core peak (day ~4 typical, ~2 fastest).

### 6. Nascent Soul (元婴)
*"A tiny infant of light opens its eyes inside your core: your soul made flesh."*
- **Unlocks:** Pets, 3rd worker slot, Dungeon 3.
- **Gate out:** Soul Nurturing Pill (Alchemy 50) + Soul Lotus ×3 → **Tribulation III**.
- **Visual:** a translucent miniature of the character floats above the head while meditating. Elder robe.
- **Pacing:** 5–9 h per level and ~30 h for the peak in a first life (~89 h total). It's first reached in life 2 at ×1.5 (3–6 h per level), and life 3 at ×2.8 runs it at 2–3 h per level.

### 7. Soul Formation (化神)
*"Your soul expands beyond your body. You sense everything within a hundred li."*
- **Unlocks:** Sect, combat art slot 3, Dungeon 4.
- **Gate out:** Void Pill (Alchemy 60) → **Tribulation IV**.
- **Visual:** a soul-sense ripple ring pulses around the character. Eyes glow.
- **Pacing:** first reached in life 4 (×4.28 Qi on the recommended route): 3–5 h per level, ~17 h for the peak. Day ~27 typical, ~15 fastest.

### 8. Void Breaking (破虚)
*"You strike, and space itself cracks. The void is no longer a wall but a door."*
- **Unlocks:** Reforge tier 2, 2nd cultivation-method slot, Dungeon 5.
- **Pacing:** the top of the v1.0 launch content. Reached around day ~23 (typical) / ~12.5 (fastest) since the ×4 refill boost (2026-10-25; was ~40 / ~22); at ×4.28, ~0.7–2.9 h per level and ~15 h for the peak, so the fastest life-4 player finishes it around day ~17 (typical ~31), well before Mahayana ships.
- **Gate out:** Mahayana Pill (Alchemy 70) → **Tribulation V**.
- **Visual:** cracks of starry void flicker around the silhouette.

### 9. Mahayana (大乘)
*"Soul, flesh, and dao fuse into one. Heaven itself begins to notice you."*
- **Unlocks:** Dungeon 6, 4th worker slot.
- **Gate out:** Great Ascension Pill (Alchemy 85) → **Tribulation VI**.
- **Visual:** a dharma wheel halo and sage robes. The body-stage sheen (see [02-Body](02-Body.md)) and the Qi aura merge into one dual-colored glow.

### 10. Great Ascension (大飞升)
*"Heaven's punishment gathers. Survive it, and you are no longer mortal."*
- **Unlocks:** Dungeon 7 (L1), Dungeon 8 + Ascension preview (L5).
- **Gate out (M3+):** Ascension Pill (Alchemy 95) + body at Diamond Vajra Body or higher → **Final Tribulation** → **Ascension** to the Immortal Plane.
- **Visual:** permanent storm clouds over the home scene. Robes shimmer with thunder runes. A pillar of light appears at peak.

### → Ascension
*"You ascend. The mortal world becomes a memory."*
- A one-way move to the **Immortal Plane** (Loose Immortal → Dao Immortal). It's the second prestige layer above Rebirth:
  - Rebirth multipliers convert into permanent **Dao Marks**.
  - The Mortal realm, maps, and grounds are left behind.
  - Karma, perks, life skills, pets, and items are kept.
- Full rules and the other 9 Planes: [16-Planes-Ascension](16-Planes-Ascension.md).

---

## Heavenly Tribulations
### Shared rules
- A tribulation starts automatically after a successful breakthrough roll. You can **postpone** it: your state is saved as "Breakthrough pending", and the gate pill and Qi are already spent. Postponing is **unlimited** (idle-friendly), with a gentle reminder, and the game offers a one-tap **refill Routine** (Train to full → Meditate to full).
  - While pending, the cultivator stays at the peak level. The pools still refill, and Max Qi keeps growing (no cap) while the pool is full; it jumps to the new realm's base once the tribulation is cleared.
  - Postponing is the normal way to **refill HP and Qi before the fight**.
- It's a scripted fight: **N lightning strikes (waves)**, each dealing damage scaled to the realm. Some tribulations add a special mechanic. You survive by not dropping to 0 HP before the last strike.
- **It uses your current pools** (Vessel Model):
  - You enter with whatever HP you have right now, so **entering with low HP is risky**. Coming straight from Battle or a body breakthrough is a bad idea. Switch to **Train** first.
  - Combat arts spend your current Qi, which is low right after the breakthrough spend unless you postponed and refilled.
  - Damage taken stays after the fight, win or lose.
- **Damage taken** = strike power × (1 − body-stage reduction − lightning resist) × DEF mitigation.
  - Each completed body stage: −5% lightning damage.
  - Lightning Tempering mastery: +1% lightning resist per level.
  - Karma perk *Tribulation Scar*: −10% per rank.
- Healing Pills and food buffs work during tribulations. Pets do not take part (heaven judges you alone).
- **On loss:**
  - Your HP hits 0 and you get **Internal Injury** ([02-Systems §1b](../02-Systems.md)), as in any combat. Nothing else is lost.
  - You stay at Peak with "Breakthrough pending". You can retry after a **10-minute** cooldown, or immediately once per day via rewarded ad. Realistically, you must heal (Train or Healing Pills) before retrying.
  - Routines never auto-start a tribulation.
- **On win:** you enter the new realm. Max Qi jumps to the new base and the consolidation refill begins. HP stays at whatever the strikes left.
- **Rewards (first clear):** realm entry, Thunder Essence, a title, Jade.
- **Pre-fight screen:**
  - Shows recommended HP and DEF, and your **current HP / Max HP and current Qi**.
  - Gives a survival estimate (Low / Fair / Good / Certain) based on current HP, not max.
  - When the estimate is Low, offers a "Heal first" shortcut (Healing Pills, or postpone).

### Tribulation list
| # | Name | Gate | Strikes | Special mechanic | Mainly checks | First-clear rewards |
|---|---|---|---|---|---|---|
| I | Three-Strike Lightning | FE → GC | 3 | None. Teaches the system | HP | Thunder Essence ×3, 50 Jade, title *Thunder-Touched* |
| II | Six-Strike Lightning | GC → NS | 6 | Strike 6 deals ×2 damage | HP, DEF | Thunder Essence ×6, 80 Jade |
| III | Nine-Strike Lightning | NS → SF | 9 | Strikes 4–9 leave **Paralysis**: −20% healing until the end | HP, DEF, healing (pills, base regen) | Thunder Essence ×10, 100 Jade, title *Nine-Strike Survivor* |
| IV | Heart Demon Trial | SF → VB | 3 phases | You fight a **mirror copy** of yourself at **90% of your stats** (same gear, skills, and **same current HP/Qi** you enter with). No lightning | Balanced ATK/HP, combat arts | Thunder Essence ×12, 120 Jade, title *Heart Unshaken* |
| V | Purple Divine Thunder | VB → MA | 9 | Each strike reduces SPD by 10% (stacking). A slow build gets hit more | HP, DEF, SPD | Thunder Essence ×15, 150 Jade |
| VI | Nine Heavens Thunder | MA → GA | 9 + guardian | After strike 9, a **Heavenly Guardian** boss appears that you must defeat | Everything | Thunder Essence ×30, 250 Jade, title *Calamity Walker* |
| Final | Heavenly Dao Judgement | GA peak → Ascension | 3 phases | Phase 1: lightning. Phase 2: heart demon. Phase 3: Heavenly Dao Avatar fight | Everything | Immortal title, **Ascension** (M3+) |

**Tribulation I numbers (set in M1 playtests, 2026-10-22):** "Heaven asks" Max HP **9,000** (the median typical player at GC entry, ~10K HP at Iron Bone ~3, ÷ 1.12 as F21 shows); each strike deals about **43.5%** of that (strike power ≈ 4,100, damage = power × (1 − resist) × power/(power + DEF), variance **±30%**); recommended DEF ≈ 21 (Iron Bone 3 + a T2 robe). Healing Pills fire at most twice between the 3 strikes. Results: full HP + 3 pills ≈ 84% (Good); 82% HP + 3 pills ≈ 65% (Fair, the F21 sample); full HP, no pills ≈ 7% (Low). Training to full and more Max HP are the intended answers.

**Tribulations II–IV numbers (v1.0, built and tuned with the playthrough bot on the recommended route, 2026-11-23; game units, ×100 the board numbers):**
- **II · Six-Strike Lightning:** "Heaven asks" Max HP **90M** (the typical player reaches GC 9 in life 2 at Silver Marrow ~1 with ~100M Max HP); each strike ≈ **25%** of that, the 6th ×2 (≈ 1.75× the asked HP in all), recommended DEF = Silver Marrow 3 + a robe, resist 10%. With a Healing Pill stock (the typical player keeps ~12) it's Good from full HP, Fair after the roll; without pills it's Low.
- **III · Nine-Strike Lightning:** "Heaven asks" **180M** (Silver Marrow 9 at NS 9 in life 4); each strike ≈ **27%**, Paralysis from strike 4 (Healing Pills and base regen ×0.8 until the end), resist 10%. Nine strikes test healing: with 12 pills at what Heaven asks it's a real risk, with 3 it's Low; growing the body (the bot waits for Silver Marrow 8–9) makes it Good.
- **IV · Heart Demon Trial** (retuned in the balance pass of 2026-11-23 to be a real test): no lightning and no strike count. The mirror is built from you when you face it: 90% of your Max HP / ATK / DEF / SPD, 90% of your **current** HP and Qi, **your sword and ×Damage pendant** (before, it struck bare-handed), your slotted arts in your order (cast from its own Qi, same costs and cooldowns, and it keeps your Qi floor), basic hits and crits; its HP shows as **3 bars**. **It carries half your pouch** (half your Healing / Greater Healing Pills, rounded down, used at your F11 threshold, each restoring the same share of its Max HP), and **its fury grows as its bars break: +100% damage at the second bar, +200% at the third** (Remote Config `heart_demon_fury`, default 1). Bars never come back, so entering hurt hands it its fury early. No boss enrage (a prepared duel runs past 60 s); a stalemate after 600 s counts as a loss. Your pill cooldown now runs during the duel (before, only one pill could fire). Pets wait below; Golden Bell Cover's damage reduction counts. The **Heart Demon Ward Pill takes 25% off its Max HP** (so its pills heal less too). **F21's chance is 32 headless duels** on a copy of you with a fixed seed (like the boss Power Check), since a closed form read this close, swingy duel badly. Measured on the playthrough bot's SF 9 saves (80 duels each): full HP + Ward + 6–12 Healing Pills **79–100% (Good)**, the same without the Ward **34–78% (Fair)**, no pills 29–59% with the Ward and 4–10% without. That matches I–III at their intended preparation (Good from full HP with pills) and makes the Ward Pill and a pill stock the intended answers. The playthrough bot (typical player) clears it on day 19–27 of the route, sometimes after one loss.
- Lightning resist now also adds **Lightning Tempering** mastery (+1% per level); Golden Bell Cover's damage reduction (≤ 30%) cuts every strike.

*The Fire & Wind Calamity (Fire waves apply Burn, Wind waves remove buffs) has moved to the Immortal Plane ([16-Planes-Ascension](16-Planes-Ascension.md)).*

### Tribulation presentation
- The screen darkens and clouds gather. Each strike: a white flash, screen shake, damage number, HP bar.
- Surviving the final strike: light pours down, a gong sounds, and the character transforms into the new realm's look.
- Haptics on each strike (respects the vibration setting).

## Decisions
- **Postponing a tribulation:** unlimited, with a gentle reminder.
- **Heart Demon mirror:** 90% of your stats.
- **Tribulations count as Battle:** only base regen plus pills heal during the fight (confirmed).
- **Refill Routine:** offered with one tap when postponing.
- **Qi Sea** unlocks the Pendant slot and the Sword Pavilion's rotating stock.
