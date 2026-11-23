# 04 — Dungeons (Secret Realms) & Trial Tower

Names follow [00-Registry](00-Registry.md). Combat rules follow [03-Combat-Maps](03-Combat-Maps.md) (HP carries between waves, A7).

---

## Shared Rules (all 8 dungeons)

### Entries
| Source | Entries | Notes |
|---|---|---|
| Free daily | **3 per dungeon** | Reset at 04:00 local server day |
| Rewarded ad | +1 per dungeon | Max **2 ad entries/day across all dungeons** (05-Monetization cap) |
| Jade | +1 per purchase (20 → 40 Jade) | Max **2/day across all dungeons** |
| Weekend bonus (LiveOps) | +1 per dungeon | Sat–Sun |

Unused entries **don't** stack. The one exception is the Dungeon Diver achievement (100 runs): it stores 1 unused entry per dungeon over the daily reset ([11-Quests-Achievements](11-Quests-Achievements.md)).

### Run structure
- **10 waves + boss.** Waves 1–9 use 3–6 monsters drawn from the dungeon's pool. Wave 5 is an **elite** (one monster ×3 HP). Wave 10 is a **mini-boss**.
- **Enter with your current pools.** A run starts with whatever HP and Qi you have now (shared Vessel pools, [02-Systems §0](../02-Systems.md)). HP, Qi, statuses, and pill cooldowns carry over between waves, and **your pools stay depleted after the run.** The entry screen warns below 70% HP or Qi.
- **No retreat point inside a run.** Dungeons count as the Battle activity, so only slow base regen applies (10% of the Meditate/Train rate). Reaching 0 HP ends the run (a loss) and adds one **Internal Injury** stack (5 min). Healer pets and Healing Pills are the only in-run heals.
- **Consumable slot:** 1 Healing Pill stack and 1 buff pill. The Healing Pill fires at the one **Healing Pill auto-use** setting (Combat settings, default 40% HP); the buff pill is used at run start.
- **Time limit:** 3 min total. The boss enrages at 60 s into its fight (A7).
- **Loss:** the run ends, cleared waves pay **50%**, and the entry is consumed.

### Difficulty tiers
Each dungeon has **5 tiers (I–V)**. Tier I unlocks with the dungeon. Each further tier unlocks **2 levels** into the realm (or later), and is gated by clearing the previous tier.

| Tier | Monster power (vs Tier I) | Reward multiplier | Recommended |
|---|---|---|---|
| I | ×1 | ×1 | Realm Lvl 1–2 |
| II | ×2.2 | ×1.6 | Lvl 3–4 |
| III | ×4.8 | ×2.5 | Lvl 5–6 |
| IV | ×10 | ×4 | Lvl 7–8 |
| V | ×22 | ×6, + exclusive drop table | Lvl 9 / next realm |

### Stars & Sweep
| Star | Condition |
|---|---|
| ★ | Clear |
| ★★ | Clear with ≥50% HP remaining |
| ★★★ | Clear in under 90 s |

- **Sweep:** after clearing a tier once (**★**), *Sweep* spends an entry and grants **100% of normal rewards** instantly (no first-clear bonus). This is the idle-friendly path.
- **Sweep All:** unlocked at SF (or Karma perk). It spends all remaining entries on your highest cleared tiers at once. Higher ★ ratings give first-time bonus rewards and achievements, not Sweep access.
- **First-clear bonus** per tier: Jade (20 / 30 / 50 / 80 / 120) plus a guaranteed rare item from the exclusive table.

### Weekly modifiers (rotate Monday, all dungeons)
| Modifier | Effect | Bonus |
|---|---|---|
| Elemental Surge (one element) | Monsters of that element +30% ATK | +20% materials |
| Iron Wall | All monsters +50% DEF | +20% stones |
| Swarm Tide | +2 monsters per wave | +25% Beast Cores |
| Frenzy | Monsters +30% SPD | +1 extra boss loot roll |
| Barren Qi | Your Qi regen halved during the run | +20% Manual Fragments / eggs |
| Calm (no modifier) | — | — |

Modifiers are shown on the entry screen. The rewards bonus applies to sweeps too.

---

## D1. Spirit Vein Cave · FE 1 · Earth/Metal · M1
**Theme:** an abandoned spirit-stone mine overrun by ore spirits.
- **Wave pool:** Ore Sprite (Swarm, Earth), Crystal Bat (Swift, Metal), Vein Golem (Tank, Earth), Miner's Ghost (Caster, Water)
- **Mini-boss (wave 10):** Overseer Golem (Tank). Shield 20% HP.
- **Boss: Crystal Vein Wyrm** (Earth, Brute). Crystal Spikes deal 200% and Bleed. **P2:** encases itself in crystal (Shield 30% HP). Armor Pierce bonus vs the shield.

| Reward (Tier I base) | Amount / chance |
|---|---|
| Spirit Stones | ~15 min of T2 map income |
| Copper / Iron Ore | 20–40 |
| **Spirit Crystal** | 3–6 (main early source for the Golden Core Pill) |
| Refining Stone | 3–5 |
| Gear T2 | 1 roll, Earth+ rarity ×2 weight |
| Exclusive (Tier V) | Thunder Crystal 1–2, Spirit Pearl 10% |

## D2. Ancient Tomb of Sword Saints · GC 1 · Metal · M2
**Theme:** a tomb of past sword cultivators. Puppets and lingering sword intent.
- **Wave pool:** Sword Puppet (Tank), Sword Spirit (Swift), Tomb Guardian (Brute), Sword Ghost (Caster), all Metal
- **Mini-boss:** Guardian of the First Blade (Brute). Armor Break.
- **Boss: Sword Saint's Shade** (Metal, Swift). Copies your highest-damage combat art once. **P2:** Sword Domain, a hit every 1 s for 60% ATK and Bleed.

| Reward | Amount / chance |
|---|---|
| **Manual Fragment** | 3–6 (main source) |
| Technique manual (whole) | 5% (Tier V: 15%) |
| Sword T3–T7 (scales with tier) | 1 guaranteed, Earth+ rarity ×2. **50% Flying Sword** (Sword Saint's → Ghost-Light → Starfall → Ascendant by tier I–V) |
| Legendary: Sword Saint's Last Intent | 0.5% per clear (pity 150 clears) |
| Spirit Stones | ~15 min of T3 income |
| Exclusive (Tier V) | Combat art *Thousand Blades* (first clear), Sword Intent Shard 5% |

## D3. Beast Valley · NS 1 · Wood/Earth · M2
**Theme:** a hidden valley where spirit beasts nest.
- **Wave pool:** Horned Wolf (Swift, Wood), Rock Bear (Brute, Earth), Spirit Monkey Troop (Swarm, Wood), Elder Owl (Caster, Water), Armored Boar (Tank, Earth)
- **Mini-boss:** Alpha Tiger (Brute). Leaps for Stun.
- **Boss: Beast Mother** (Wood, Tank). Calls 2 random cubs every 15 s. **P2:** Maternal Fury. +10% ATK per cub alive.

| Reward | Amount / chance |
|---|---|
| **Spirit Beast Egg** (tier = realm tier) | 30% (Tier V: 60%, +1 rarity) |
| Beast Core T4 | 5–10 |
| Pet food ingredients (Silver Carp / Spirit Rice) | 5–10 |
| Spirit Stones | ~15 min of T4 income |
| Exclusive (Tier V) | Rare-rarity egg guaranteed on first clear |

**D2 and D3 as built (v1.0, 2026-11; `game/lib/core/content/dungeons.dart`):**
- **Tiers** at the realm's levels 1/3/5/7/9 (D2 GC, on the M1 reference; D3 NS, on the M2 ladder), like D1. **Gates:** D2 needs GC 1 and Spirit Vein Cave Tier II; D3 needs NS 1 and Tomb Tier II.
- **D2 sword tier by dungeon tier:** I–II T3, III T4, IV T5, V T6 (the Flying Swords' table in 05-Equipment; Tier V's Ascendant Flying Sword and T7 are M3, so Tier V drops T6 swords and the Starfall). Half the guaranteed swords are Flying Swords. **First clear of a tier:** that tier's Flying Sword (Earth). Tier V's first clear also teaches *Thousand Blades*. The random manual (5%, V 15%) draws Metal techniques twice as often. **Sword Saint's Last Intent:** 0.5% per clear or sweep, guaranteed by the 150th, at the tier's sword tier. **Not built:** Sword Intent Shard (an M3 material with no icon yet).
- **D3:** the egg is the Spirit Beast Egg of your realm's tier (T4 at NS); Tier V's "+1 rarity" is read as one egg tier up, and Tier V's first clear guarantees that egg. Pet food: Silver Carp or Spirit Rice. Beast Valley drops no gear.
- **Sweep All** is in the simulation (from SF: every entry left on the highest cleared tiers); F17 has no button for it yet (no board).
- F17 shows each open dungeon as a full card and the next sealed one as its locked strip with its conditions; with a third open dungeon the list scrolls (up to five cards at Void Breaking; board states F17M4, F17M5).

## D4. Herb King's Garden · SF 1 · Wood · M2
**Theme:** the overgrown garden of an ancient alchemist. The plants fight back.
- **Wave pool:** Thorn Vine (Tank), Pollen Swarm (Swarm), Mandrake Screamer (Caster, Stun), Herb Spirit Deer (Swift), all Wood
- **Mini-boss:** Corpse Flower (Caster). A Poison aura.
- **Boss: Herb King** (Wood, Caster). Heals 3% per second while any flower is alive (flowers spawn every 10 s). **P2:** Spore Cloud. Poison ×3 stacks and −30% healing.

| Reward | Amount / chance |
|---|---|
| Soul Lotus | 1–3 (gate material for NS → SF if the player missed it on map 10) |
| Blood Ginseng | 2–4 |
| Star Orchid | 10% (Tier III+) |
| Nine-Leaf Immortal Grass | 1% (Tier V only) |
| **Seeds** for Spirit Fields (herb of the tier) | 2–4 |
| Spirit Stones | ~15 min of T5 income |

## D5. Void Labyrinth · VB 1 · Earth/Water · M2
**Theme:** a shifting maze between spaces. Each run has 3 random path choices.
- **Special rule:** after waves 3 and 6, the run **auto-picks 1 of 3 paths** (a setting lets you choose manually): Treasure (+loot, harder wave), Rest (restore 40% HP and Qi; the restored HP counts toward your real pool), or Shortcut (skip a wave, −loot).
- **Wave pool:** Rift Stalker (Swift, Earth), Void Moth Swarm (Swarm, Water), Space Warden (Tank, Earth), Mirror Phantom (Caster, Water)
- **Mini-boss:** Labyrinth Minotaur (Brute). Charge and Stun.
- **Boss: Void Weaver** (Water, Caster). Teleports every 8 s (untargetable 1 s), swaps your buffs for debuffs once. **P2:** splits into 3 images. Only the real one takes damage (auto-targeting finds it after 2 s).

| Reward | Amount / chance |
|---|---|
| **Dao Pattern Stone** | 1–3 (main source) |
| Void Weaver's Needle (T6 Flying Sword) | 8% (Tier V: 15%) |
| Void Stone | 5–10 |
| Gear T6 | 1 roll |
| Spirit Stones | ~15 min of T6 income |
| Exclusive (Tier V) | Void Core 10% |

**D4 and D5 as built (v1.0, 2026-11-23; `game/lib/core/content/dungeons.dart`, `monsters_m2.dart`, `sim/dungeon.dart`, `sim/combat.dart`):**
- **Tiers** at the realm's levels 1/3/5/7/9 on the M2 ladder (D4 SF 1–9, power 54–62; D5 VB 1–9, power 63–71), like D3. **Gates:** D4 needs SF 1 and Beast Valley Tier II; D5 needs VB 1 and the Garden Tier II. The unlock cards ship (`dungeon_4` at SF 1, `dungeon_5` at VB 1; `dungeon_2`/`dungeon_3` were switched on with them), regions 5 and 6 carry the dungeons on their maps, and the Path's chapter 6 step "clear the Void Labyrinth" is live (it now needs a clear of that dungeon; only D1's step still counts any dungeon win, for old saves).
- **Monsters:** the wave pools, mini-bosses and bosses use the shared dungeon factors (waves 35% HP and damage, bosses 60% HP and 80% damage) and follow the M2 ladder, so they are scale-free like D3. The Void Moth Swarm of map 15 joins the Labyrinth's waves. The Mandrake Screamer's Stun is a 0.8× scream every 9 s; the Corpse Flower's Poison aura adds a stack every 3 s (0.3% Max HP/s, up to 3); the Labyrinth Minotaur charges every 10 s (1.6×, Stun 1 s).
- **Herb King** (atkScale 0.8, like the Shade and the Beast Mother): a flower blooms every 10 s with 6% of his Max HP (up to 3 at once). Flowers don't strike; your blows hit them first (as summons), and he heals 3% of Max HP per second while any lives. **P2 Spore Cloud:** Poison topped up to 3 stacks every 6 s (0.3% Max HP/s each) and −30% to your healing for the rest of the fight. *Simplified:* flowers have no sprites (the boss bar shows the "Adds" chip); auto-targeting always strikes a flower first.
- **Void Weaver** (atkScale 1.0, set so the run ends near Beast Valley's HP margin): blinks every 8 s (untargetable 1 s, no status on landing). **Swaps your buffs** once, at 12 s: shield, DEF buff and taunt are removed and you take Armor Break (6 s) and Slow (4 s), or 4 s / 2 s when you had no buff. **P2:** splits into 3 images; for 2 s after the split and after each blink, a blow strikes an image 2 times in 3 (a miss). *Simplified:* the images neither strike nor take damage; they are not drawn (the miss floats show them).
- **Paths (D5):** after waves 3 and 6 the run forks. **Treasure:** ×1.3 loot for the run, and the next wave gets +1 monster with ×1.5 HP and ×1.3 damage. **Rest:** +40% Max HP and Qi into your real pools. **Shortcut:** the next wave is skipped (it counts as cleared), ×0.85 loot. The loot factors multiply and apply to stones and the table (a loss pays its 50% share of them too). **Auto-pick** (default): Rest below 55% HP or 35% Qi; Shortcut when the pace so far would miss the 3-minute limit (the boss counted as ~3 waves); else Treasure. **Choose myself** (Combat settings F11, row "Labyrinth paths", shown once D5 is open): the Battle screen shows a fork panel (Treasure / Rest / Shortcut, the auto pick outlined in gold); the 3-minute clock stops while it waits; after 10 s (or offline) the auto pick is taken. Sweeps take no paths (100% of normal rewards).
- **D4 loot (Tier I base, × the tier multiplier):** Soul Lotus 1–3, Blood Ginseng 2–4, seeds 2–4 of the tier's herb (I–II Soul Lotus, III–IV Blood Ginseng, V Star Orchid: the Spirit Field herbs in the Farming band), Star Orchid ×1 at 10% from Tier III, Nine-Leaf Immortal Grass ×1 at 1% at Tier V only, stones 180,000 (360 × 2,000 × 0.25). No gear. **First clear:** a Star Orchid; Tier V's: Nine-Leaf Immortal Grass.
- **D5 loot:** Dao Pattern Stone 1–3, Void Stone 5–10, one T6 gear roll (Earth+ ×2 weight, like D1's), stones 1,260,000 (360 × 14,000 × 0.25), Void Weaver's Needle 8% (Tier V 15%, a dungeon rarity roll), Void Core ×1 at 10% at Tier V only. **First clear:** a Void Core; Tier V's: Void Weaver's Needle (Earth).
- **Balance (reference cultivator, no gear or arts, full pools, `test/core/dungeon_d4d5_test.dart`):** D4 Tier I at SF 1 and Tier V at SF 9: 12/12 wins, clears in 130–157 s (mean ~141 s), ending at ~11% HP; D5 Tier I at VB 1 and Tier V at VB 9: 12/12 wins, 133–146 s (mean ~138 s), ~28% HP left. From full HP the mini-bosses and bosses win 100% of duels, like D2/D3 (D2 at GC 1: 10/12 wins, ~5% HP left; D3 at NS 1: 12/12, ~26%). The reference clears ★ only; ★★ needs gear or arts, ★★★ (under 90 s) a strong build.
- **Art:** every D4/D5 monster draws a manifest stand-in until its own sprite is approved (Thorn Vine is done). Battle backgrounds `dun04`, `dun05` (3 layers each) and the islands ship; the stage has a mist and particle look for each.

## D6. Dragon Palace · MA 1 · Water · M3
**Theme:** an undersea palace of a fallen dragon clan.
- **Wave pool:** Shrimp Soldier Squad (Swarm), Crab General (Tank), Dragon Maiden (Caster), Sea Serpent (Swift), Turtle Minister (Tank), all Water
- **Mini-boss:** Palace Guard Captain (Brute, Metal).
- **Boss: Dragon King of the Deep** (Water, Brute). Dragon Roar: −20% your ATK. Tsunami: 300% and Slow. **P2:** True Dragon Form. Immune to Stun, +30% SPD.

| Reward | Amount / chance |
|---|---|
| **Dragon Blood** | 1–2 |
| Spirit Beast Egg T7 (dragon-type pool) | 10% (Tier V: 25%) |
| Dragon Pearl | 5% |
| Dragon Carp | 3–6 |
| Spirit Stones | ~15 min of T7 income |

## D7. Heavenly Tribulation Pool · GA 1 · Metal · M3
**Theme:** a lake where heavenly lightning has struck for millennia. A training ground for tribulations.
- **Special rule:** every wave includes a lightning strike (6% max HP, reduced by tribulation resist from body stage and Lightning Tempering). It's a rehearsal for real tribulations.
- **Wave pool:** Lightning Elemental (Caster), Thunder Beast (Brute), Storm Sprite Swarm (Swarm), Charged Golem (Tank), all Metal
- **Mini-boss:** Tribulation Remnant (Caster). Chain Lightning.
- **Boss: Thunder Tribulation Spirit** (Metal, Caster). 9 escalating bolts (100% → 300%). **P2:** Heart Demon Echo, a copy of you at 50% stats.

| Reward | Amount / chance |
|---|---|
| **Thunder Essence** | 2–4 (main source) |
| Thunderstruck Peach Wood | 5–10 |
| Gear T8 (lightning-resist affix ×3 weight) | 1 roll. Weapon rolls are the **Tribulation Thunder Flying Sword** |
| Kirin Blood | 3% |
| Spirit Stones | ~15 min of T8 income |

## D8. Immortal Cave Ruins · GA 5 · All · M3
**Theme:** the sealed cave of an ascended immortal. The last test before Heaven's Gate.
- **Special rule:** the element of each wave rotates (like Heaven's Gate). Rewards are tuned for **Immortal rarity**.
- **Wave pool:** Immortal Puppet (Tank), Formation Spirit (Caster), Guardian Beast (Brute), Talisman Swarm (Swarm), Sword Light (Swift), all rotating elements
- **Mini-boss:** Cave Guardian Qilin (Brute).
- **Boss: Echo of the Ascended** (All, Caster). Uses one combat art from every element in turn. **P2:** Immortal Domain, −50% your Dodge and Crit. A pure stat check.

| Reward | Amount / chance |
|---|---|
| Gear T9 | 1 guaranteed, **Immortal rarity 3%** (Tier V: 8%). Weapon rolls are the **Immortal Ancestor Flying Sword** |
| Dao Fragment | 5% |
| Dao Pattern Stone | 2–4 |
| Nine-Leaf Immortal Grass | 3% |
| Spirit Stones | ~15 min of T9 income |

---

## Trial Tower (endless) · GC 1 · M2
**Purpose:** an endless power benchmark, a weekly goal, and the future leaderboard (M3).

### Rules
- **No entry limit.** Climb floor by floor until you lose. Each floor is a **single fight** (1–3 monsters). Every **10th floor is a boss** (a reused map boss with tower scaling).
- Monster power: `floor 1 ≈ GC 1 map zone 1`, then **×1.08 per floor**. The element and archetype mix rotates by floor.
- **Enter with your current pools.** No full heal between floors (only base regen). HP and Qi carry over, and stay depleted when you stop. Every 10th floor restores 30% HP and Qi. A loss (0 HP) causes **Internal Injury**. Tip: climb after a Meditate + Train session, with full pools.
- **Not simulated offline.** It's an active-play feature. A **"Climb"** button auto-fights until the first loss (seconds to resolve, with a skippable animation).
- **Weekly reset:** every Monday the tower resets to your **checkpoint** (the last multiple of 10 below your best floor, minus 20).

### Rewards
| Type | Reward |
|---|---|
| First clear of each floor | Spirit Stones (scales with floor) |
| First clear of each 10th floor | 30 Jade + Refining Stones ×5 |
| Every 50th floor (first time) | Title + cosmetic aura piece, Dao Pattern Stone ×3 |
| **Weekly chest** (by highest floor this week) | Tiered: floors 10/25/50/75/100/150+ give Jade (20 → 200), Manual Fragments, Spirit Beast Egg (100+) |

**Weekly chest tiers (decided 2026-10-20, board F19):** floor 10 → 20 Jade · 25 → 40 Jade · 50 → 60 Jade + 5 Manual Fragments · 75 → 100 Jade · 100 → 150 Jade + Spirit Beast Egg · 150 → 200 Jade. Claimed on the weekly reset.

**Extra entries (dungeons):** 20 Jade each (max 2 per day) or by ad (max 2). The Dungeons screen (F17) shows both counters, the week's modifier strip, and the player's pools with a warning below 70%.

### Leaderboard (M3)
- Weekly ranking by highest floor, then fastest clear time as the tiebreaker. Brackets of 100 players by realm.
- Top 10% get a cosmetic frame for the week. Rewards are cosmetic only (no power), in line with 05-Monetization.

---

## Unlock & Milestone Summary
| Dungeon | Unlock | Gate rule | Milestone |
|---|---|---|---|
| D1 Spirit Vein Cave | FE 1 | — | M1 |
| D2 Ancient Tomb of Sword Saints | GC 1 | D1 Tier II cleared | M2 |
| D3 Beast Valley | NS 1 | D2 Tier II | M2 |
| D4 Herb King's Garden | SF 1 | D3 Tier II | M2 |
| D5 Void Labyrinth | VB 1 | D4 Tier II | M2 |
| D6 Dragon Palace | MA 1 | D5 Tier II | M3 |
| D7 Heavenly Tribulation Pool | GA 1 | D6 Tier II | M3 |
| D8 Immortal Cave Ruins | GA 5 | D7 Tier II | M3 |
| Trial Tower | GC 1 | — | M2 (leaderboard M3) |

## Decisions
- Entries are **per dungeon** (3/day each), not a shared pool.
- Sweep needs only **★** (one clear).
- Void Labyrinth paths auto-pick by default, with a manual setting.
- Trial Tower stays active play (no offline auto-climb). It's the competitive leaderboard.
- Rebirth **resets** dungeon tier progress. The *Dungeon Sweeper* Karma perk keeps past tiers sweepable.
