# 09 — Pets (Spirit Beasts)

**Unlock:** NS 1 (see [00-Registry](00-Registry.md)). **Milestone:** M2 (T1–T6 pets), M3 (T7–T9 pets).
Pets are kept through Rebirth.

## Slots
| Slot | Unlock | Effect |
|---|---|---|
| Active pet | NS 1 | Fights alongside you (its assist), **and** gives its passive bonus |
| Passive slot 1 | NS 1 | Passive bonus only |
| Passive slot 2 | SF 1 | Passive bonus only |
| Passive slot 3 | VB 1 | Passive bonus only |

- The active pet can be targeted by enemies (it has HP = 30% of yours). If it's knocked out, it returns next fight. Taunt arts protect it. **As built (balance pass 2026-11-23):** each enemy action strikes the pet instead of you with a **20%** chance (assumption) while it stands, isn't swallowed (Star-Eater Leviathan) and you aren't taunting; a knocked-out pet gives no assist for the rest of that fight. **Earth Wall** taunts for 4 s (03-Combat-Maps A6): every enemy action goes to you, which keeps the pet up through a boss's burst. Pets are never hit in tribulations (they don't take part). Code: `petTargetChance`, `tauntArts` (content/pets.dart), `_enemyAct` (sim/combat.dart).
- **Assist power** = your ATK × (0.2 + 0.005 × pet level) × stage multiplier. It fires on its own cooldown.
- **Stage multipliers** (assist and passive): Stage 1 ×1.0 · Stage 2 ×1.5 · Stage 3 ×2.25.
- **Shared pools ([02-Systems §0](../02-Systems.md)):** the pet's own HP is separate and resets each fight. **Your** HP and Qi are the shared Vessel pools, so:
  - **Healer pets are allowed and intended.** In battle, HP only has slow **base regen** (10% of the Train rate; [02-Systems §0b](../02-Systems.md)), so healer assists (Jade Rabbit, Star Whale Calf, Taotie Pup's lifesteal) are the **main in-battle healing, alongside Healing Pills**. They restore your **real HP pool**, push back the retreat point, and lengthen every Battle step. That makes them the go-to active pets for loot-focused players. Heals are always a **% of your Max HP**, so they scale with the body.
  - **Taunt/shield pets** (Iron-Back Turtle line) reduce the damage you take, which also lengthens Battle steps.
  - Assists only fire in combat. Pets don't heal you during Train or Meditate (training already refills the pools).
  - Passive **+Qi %** bonuses raise the Qi rate (refill and growth) and stack multiplicatively with the Talisman. **+Max Qi %** (Kraken Spawn) raises the pool size, which is also the headroom for combat arts and for chaining breakthroughs.

## Pet Roster (20)
| # | Pet | Element | Rarity | Tier | Source | Active assist (every N s) | Passive (Stage 1) | Evolutions (2 → 3) |
|---|---|---|---|---|---|---|---|---|
| 1 | Spirit Fox | Fire | Spirit | T1 | D3 egg | Fire Bite: 80% + Burn (6 s) | +5% Qi | Twin-Tail Fox → Nine-Tailed Fox |
| 2 | Jade Rabbit | Wood | Spirit | T1 | D3 egg | Heals you 5% Max HP (8 s) | +10% Farming speed | Moon Rabbit → Lunar Jade Rabbit |
| 3 | Bamboo Viper | Wood | Spirit | T1 | Capture: Bamboo Viper King | Venom Bite: Poison (6 s) | +5% Tempering | Green Python → Bamboo Dragon Serpent |
| 4 | Lake Serpent Hatchling | Water | Spirit | T2 | Capture: Lake Serpent | Water Spit: 100% + slow (7 s) | +10% Fishing speed | Lake Serpent → Flood Dragon |
| 5 | Flame Ape Youngling | Fire | Spirit | T2 | Capture: Flame Ape | Smash: 120% (6 s) | +6% ATK | Flame Ape → Blazing Ape King |
| 6 | Iron-Back Turtle | Earth | Earth | T2 | D3 egg | Taunt + Shield 10% HP (12 s) | +8% DEF | Mountain Turtle → Black Tortoise |
| 7 | Thunder Sparrow | Metal | Earth | T3 | D3 egg | Chain Lightning: 60% × 3 (8 s) | +5% SPD | Thunder Swallow → Storm Crane |
| 8 | Frost Qilin Cub | Water | Heaven | T3 | Capture: Frost Qilin | Frost Breath: 120% to all + Freeze chance (10 s) | +8% Qi, +5% HP | Frost Qilin → Ice Qilin Sovereign |
| 9 | Sand Wyrmling | Earth | Earth | T4 | Capture: Sand Wyrm | Burrow Strike: 150% (7 s) | +10% Mining speed | Sand Wyrm → Desert Dragon |
| 10 | Kraken Spawn | Water | Earth | T4 | Capture: Kraken Matriarch | Tentacle Bind: Root (9 s) | +10% Max Qi | Kraken → Abyss Kraken |
| 11 | Salamander Whelp | Fire | Earth | T5 | Capture: Lava Salamander Lord | Lava Spit: 130% + Burn (7 s) | +10% Alchemy speed | Lava Salamander → Salamander Lord |
| 12 | Golden Roc Chick | Metal | Heaven | T5 | Capture: Golden Roc | Dive: 200% (8 s) | +8% SPD, +3% Dodge | Golden Roc → Kunpeng |
| 13 | Ape Sovereign Heir | Wood | Heaven | T5 | Capture: Ancient Ape Sovereign | War Roar: your ATK +15% for 5 s (12 s) | +10% HP | Spirit Ape → Ape Sovereign |
| 14 | Void Moth | Earth | Heaven | T6 | D3 egg (T6) | Void Dust: enemies −10% DEF for 6 s (10 s) | +10% offline combat efficiency | Void Silk Moth → Void Empress Moth |
| 15 | Star Whale Calf | Water | Heaven | T6 | Capture: Star-Eater Leviathan | Heal 8% Max HP + cleanse 1 debuff (10 s) | +15% Qi | Star Whale → Star-Eater |
| 16 | Sword Spirit | Metal | Heaven | T7 | Capture: Sword Wraith Emperor | Sword Rain: 100% × 3 (8 s) | +3% Crit, +10% Crit Dmg | Sword Soul → Sword Saint Spirit |
| 17 | Azure Dragon Hatchling | Water | Heaven | T7 | D6 Dragon Palace | Water Breath: 150% to all (9 s) | +10% Qi, +5% all stats | Azure Dragon → Azure Dragon Sovereign |
| 18 | Vermilion Phoenix Chick | Fire | Immortal | T8 | Capture: Vermilion Phoenix | Revives you once per fight at 20% HP | +20% Qi | Vermilion Phoenix → Vermilion Bird |
| 19 | Thunder Kirin Foal | Metal | Immortal | T8 | Capture: Thunder Kirin | Heavenly Thunder: 300% to all (12 s) | +10% ATK, +15% Lightning Resist | Thunder Kirin → Kirin Sovereign |
| 20 | Taotie Pup | Earth | Immortal | T9 | Capture: Taotie the Devourer | Devour: 250%, heals for 50% of damage (10 s) | +10% Spirit Stone gain | Taotie → Primordial Taotie |

Milestones: pets 1–15 M2 · 16–20 M3.

## Pet Leveling
- **Level caps:** Stage 1 → 30, Stage 2 → 60, Stage 3 → 90.
- **XP sources:**
  - **Pet food**, cooked with the Cooking skill (recipes in [08-Life-Skills](08-Life-Skills.md)): Beast Chow (T1), Spirit Beast Feast (T3), Star-Grade Beast Feast (T5), Dragon-Grade Beast Feast (T6+). Food of a higher tier than the pet gives +50% XP.
  - **Beast Cores** can be fed directly at 25% of the XP of the same-tier Pet Food.
  - Duplicate pets: see Bond below.
- XP to next level: `20 × 1.12^level` (tune in the balancing spreadsheet).
- Passive bonuses grow +1% (relative) per pet level within a stage.

## Evolution
| Step | Requirements |
|---|---|
| Stage 1 → 2 | Pet level 30 · Beast Core (pet tier + 1) ×20 · Spirit Stones (= +5 enhance cost at the pet's tier: 420 × 7^(tier − 1) since 2026-10-22) |
| Stage 2 → 3 | Pet level 60 · Beast Core (pet tier + 2) ×40 · signature material ×5 (below) |

| Pet | Stage 3 signature material |
|---|---|
| Capture pets | Their boss's signature drop (for example, Frost Qilin Cub: Frost Qilin Horn; Flame Ape Youngling: Flame Ape Blood) |
| Spirit Fox | Fire Lotus ×5 |
| Jade Rabbit | Moon Pearl ×5 |
| Iron-Back Turtle | Spirit Crystal ×5 |
| Thunder Sparrow | Thunder Crystal ×5 |
| Void Moth | Void Stone ×5 |
| Azure Dragon Hatchling | Dragon Blood ×5 |

- Beast Core tiers are capped at T9 (T9 pets use T9 cores for both steps).
- Each stage changes the sprite and name (see the roster). Evolving is a celebratory moment, with an animation and a share card.

## Bond (duplicates)
Getting a pet you already own adds +1 **Bond** (max 5). Each Bond level gives +10% to that pet's passive. Duplicates past Bond 5 turn into Beast Cores (×10 of the pet's tier).

## Obtaining Pets

### Eggs (D3 Beast Valley)
- D3 drops **Spirit Beast Eggs (T1–T9)**. The tier matches the dungeon difficulty tier you cleared.
- An egg hatches into a random pet from that tier's **egg pool** (Spirit Fox, Jade Rabbit, Iron-Back Turtle, Thunder Sparrow, Void Moth; plus Azure Dragon Hatchling from D6 eggs only). Higher rarity is rarer.
- **Hatching** takes real time (1 h × egg tier) in the **Incubator** (1 slot, +1 from the Karma perk tree). Jade can speed it up.
- Bosses also have a small chance to drop an egg of their tier (registry: Spirit Beast Egg).

### Capture (map bosses)
- Bosses with a capture pet (see the roster) roll a **capture chance after each kill**, including rematches.

| Pet rarity | Base capture chance | Chance doubles after | Guaranteed by |
|---|---|---|---|
| Spirit | 1% | 50 kills | 150 kills |
| Earth | 0.5% | 100 kills | 300 kills |
| Heaven | 0.2% | 200 kills | 600 kills |
| Immortal | 0.05% | 400 kills | 1,200 kills |

- The pity counter is per boss, shown in that boss's info panel, and kept through Rebirth.
- Capture needs an **empty pet roster** spot (roster size: 20, so capture is never blocked unless the player owns every pet).
- Captures start at Stage 1, level 1.

## Pet UI
Two screens, reached from the **Pets** icon on the Hub's left rail or the Pets medallion of the Character sub-nav (locked until NS 1). Spec: [14-UI-Tutorial §2.4](14-UI-Tutorial.md).
- **Pets** (board F37): the active pet card (fights beside you), the passive slots (locked ones say "Reach SF 1" / "Reach VB 1"), the active pet's role card (for a healer: "≈ 17.5K HP/min in battle · pushes back your retreat point"), the roster grid ("7 of 20"; Evolve! tags; silhouettes for undiscovered pets with a source hint), the Incubator timer, and the capture pity strip ("Sand Wyrm 61 / 300").
- **Pet detail** (board F38): bond, the evolution line (Stage 1 → 2 → 3), role tabs (Active / Passive / Rest), level and XP, abilities, **Feed** (food grid with owned counts and XP, quantity, **Feed** and **Max**, which picks enough to reach the next level), and the **Evolve** card with its requirements and their sources.

## Decisions
- **No pet equipment.**
- **Element advantage:** the active pet uses the Wu Xing cycle like the player. **+10% damage** against an element it counters.
- **Pet expeditions** (send passive pets to gather): post-launch.
- **Healer pets are allowed** and intended as the main in-battle sustain. Heals are a % of Max HP (Jade Rabbit 5% / 8 s at Stage 1, ×1.5 and ×2.25 at later stages). Tune only if Battle steps never reach the retreat point.
