# 00 — Content Registry (single source of truth)

Every other content file uses **only** the names, tiers, and unlock points defined here. To add something new, add it here first.

Realm abbreviations (**Mortal Plane**, the launch ladder): **MO** Meridian Opening · **QC** Qi Condensation · **QS** Qi Sea · **FE** Foundation Establishment · **GC** Golden Core · **NS** Nascent Soul · **SF** Soul Formation · **VB** Void Breaking · **MA** Mahayana · **GA** Great Ascension.
Later Planes (Immortal, God, Chaos, ...) are in [16-Planes-Ascension](16-Planes-Ascension.md).

**Tier T1–T9** = the content band where something first matters:

| Tier | T1 | T2 | T3 | T4 | T5 | T6 | T7 | T8 | T9 |
|---|---|---|---|---|---|---|---|---|---|
| Realms | MO, QC, QS | FE | GC | NS | SF | VB | MA | GA 1–4 | GA 5–9 |

*Renamed from the old ladder: Qi Refining → split into MO/QC/QS · Core Formation → Golden Core · Void Refining → Void Breaking · Body Integration → removed (its T7 content moves to Mahayana) · old Mahayana content → GA early (T8) · Tribulation Transcendence → GA late (T9).*

---

## 1. Unlock Schedule
| When | Unlocks | Milestone |
|---|---|---|
| MO 1 | Qi Cultivation, Tap to cultivate, Mining, Inventory, Activities: Battle / Meditate | M0 |
| MO 5 | Combat & Maps, Equipment, Sword Pavilion shop | M0 (shop M1) |
| QC 1 | Body Cultivation, **Train** activity | M1 |
| QC 5 | Alchemy (first big recipe: Foundation Pill) | M1 |
| QS 1 | **Pendant** accessory slot, Sword Pavilion **rotating stock** | M1 |
| FE 1 | Routines, **Loadouts (3 slots)**, Forging, Woodcutting, 2nd worker slot, Dungeon 1, Daily Quests, combat art slot 2 | M1 (Loadouts, Woodcutting, Daily Quests: M2 v1.0) |
| GC 1 | Rebirth, Heavenly Tribulations (from here on), Trial Tower, Fishing, Cooking, **Spirit Fields + Farming**, Dungeon 2, Achievements | M1 (Fishing/Cooking/Fields/Tower/Achievements M2) |
| NS 1 | Pets, 3rd worker slot, Dungeon 3 | M2 |
| SF 1 | Sect, combat art slot 3, Dungeon 4 | M2 (Sect M3) |
| VB 1 | Reforge tier 2, 2nd cultivation-method slot, Dungeon 5 | M2 |
| MA 1 | Dungeon 6, 4th worker slot | M3 |
| GA 1 | Dungeon 7 | M3 |
| GA 5 | Dungeon 8, Ascension preview | M3 |

## 2. Realm Gates
| From → To | Gate pill (Alchemy lvl) | Tribulation | Target calendar day* · typical | · fastest |
|---|---|---|---|---|
| MO → QC | — (gate cost in Qi only, no roll) | — | First session (~3 min of meditation) | First session |
| QC → QS | — (gate cost in Qi only, no roll) | — | First session (~7 min) | First session |
| QS → FE | Foundation Pill (5) | — | Day 1 (~19 min of meditation) | Day 1 |
| FE → GC | Golden Core Pill (20) | I: Three-Strike Lightning | Day 1 (~0.7) | Day 1 (~0.4) |
| GC → NS | Nascent Pill (35) | II: Six-Strike Lightning | Day ~4.5 (life 2) | Day ~2.5 |
| NS → SF | Soul Nurturing Pill (50) + Soul Lotus ×3 | III: Nine-Strike Lightning | Day ~14.6 (life 4) | Day ~8 |
| SF → VB | Void Pill (60) | IV: Heart Demon Trial | **Day ~23** (life 4) | **Day ~12.5** |
| VB → MA | Mahayana Pill (70) | V: Purple Divine Thunder | Day ~31 (M3) | Day ~17 |
| MA → GA | Great Ascension Pill (85) | VI: Nine Heavens Thunder | Day ~110 (M3 target) | Day ~60 (target) |
| GA peak → **Ascension** (Immortal Plane) | Ascension Pill (95) | Final: Heavenly Dao Judgement | Day ~180 (M3+ target) | Day ~100 (target) |

*Retuned 2026-10-21 (user: the v1.0 content tops out at **Void Breaking**; a typical player should get there around day 40, the fastest around day 22). **2026-10-25 refill boost ×4, user chose faster:** every pool refill runs ×4 below Max ([03-Economy](../03-Economy.md)), costs unchanged, so the days above moved to the new results (VB ~23 / ~12.5; MA → Ascension stay M3 targets). Days count the **recommended rebirth route** ([12-Rebirth](12-Rebirth.md): rebirth at GC peak → NS 5 → NS peak, then push through SF into VB).
- **Typical** = 40/30/30 Meditate/Train/Battle, ~12 effective h/day, no tapping, no ad boosts: 4.8 h of meditation a day.
- **Fastest** = a dedicated free player: ~14 effective h/day at 45% Meditate (6.3 h), free Qi Surge ads (+2 h), ~5 min of tapping (+0.5 h): 8.8 h a day, so 1.83× the typical pace.
- Both pay a ×1.25 gate overhead (materials, failed rolls, tribulation prep). Day = Qi hours on the route × 1.25 ÷ (4.8 or 8.8). The route needs 88.3 h of first-life-equivalent Qi time to reach VB (155 h before the refill boost): 88.3 × 1.25 ÷ 4.8 ≈ **23 days** (typical), ÷ 8.8 ≈ **12.5 days** (fastest).
- Full maths in [03-Economy → Resulting milestones](../03-Economy.md); model in Balancing.xlsx (Rebirth sheet). MA → Ascension are M3 targets (old cost curve kept, retune when built).
Removed from the old ladder: Body Integration Pill, Tribulation Pill, and the Fire & Wind Calamity (moved to the Immortal Plane).

## 3. Maps (26) & Bosses
| # | Map | Element | Realm range | Boss | Signature boss drop |
|---|---|---|---|---|---|
| 1 | Misty Bamboo Grove | Wood | MO 5 – QC 9 | Bamboo Viper King | Viper Fang, Viper Blood |
| 2 | Bandit Pass | Metal | QC 7 – FE 3 | Bandit Chief Zhao | Bandit Treasure Map (stones) |
| 3 | Moonlit Lake | Water | FE 1–5 | Lake Serpent | Serpent Scale |
| 4 | Ember Hills | Fire | FE 4–9 | Flame Ape | Flame Ape Blood |
| 5 | Old Sect Ruins | Earth | FE 8 – GC 3 | Fallen Elder | Elder's Manual Fragment |
| 6 | Thunder Peak | Metal | GC 2–6 | Thunder Hawk | Thunder Hawk Blood |
| 7 | Poison Marsh | Wood | GC 5–9 | Thousand-Year Toad | Toad Venom Sac |
| 8 | Frozen Abyss | Water | GC 8 – NS 2 | Frost Qilin | Qilin Blood, Frost Qilin Horn |
| 9 | Crimson Desert | Fire | NS 1–5 | Sand Wyrm | Wyrm Blood |
| 10 | Ghost Mist Forest | Earth | NS 4–9 | Corpse King | Yin Soul Jade |
| 11 | Azure Sea Isles | Water | NS 7 – SF 2 | Kraken Matriarch | Kraken Ink |
| 12 | Sky Bridge Peaks | Metal | SF 1–5 | Golden Roc | Roc Feather, Roc Blood |
| 13 | Scorched Volcano | Fire | SF 4–9 | Lava Salamander Lord | Salamander Heart |
| 14 | Spirit Beast Plains | Wood | SF 7 – VB 2 | Ancient Ape Sovereign | Sovereign Blood |
| 15 | Shattered Realm | Earth | VB 1–5 | Void Golem | Void Core |
| 16 | Star Sea Ruins | Water | VB 4–9 | Star-Eater Leviathan | Leviathan Blood |
| 17 | Demon Border | Fire | VB 7 – MA 2 | Demon General | Demon Seal |
| 18 | Heavenly Sword Tomb | Metal | MA 1–5 | Sword Wraith Emperor | Sword Intent Shard |
| 19 | Primordial Jungle | Wood | MA 4–9 | Elder Treant | Treant Heartwood |
| 20 | Abyssal Rift | Water | MA 7 – GA 1 | Abyss Dragon | Dragon Blood |
| 21 | Celestial Ruins | Earth | GA 1–3 | Fallen Celestial | Celestial Feather |
| 22 | Phoenix Nest | Fire | GA 2–5 | Vermilion Phoenix | Phoenix Blood |
| 23 | Thunder Sea | Metal | GA 4–6 | Thunder Kirin | Kirin Blood |
| 24 | Nine Heavens Stair | Metal | GA 5–7 | Heavenly General | General's Seal |
| 25 | Chaos Wastes | Earth | GA 6–9 | Taotie the Devourer | Chaos Essence |
| 26 | Heaven's Gate | All | GA 8–9 | Heavenly Dao Avatar | Dao Fragment |

Milestones: maps 1–8 M1, 9–17 M2, 18–26 M3.
**Cultivation Grounds:** each map's first boss clear unlocks one Meditation Site or Training Ground. Names, multipliers, and upkeep are in [15-Cultivation-Grounds](15-Cultivation-Grounds.md).
**Boss rematches:** after the first clear, a map's boss respawns every 10 min while you farm zone 3, including offline. The first-kill reward and guaranteed technique manual are one-time; signature drops, bloods, and pet captures repeat. (Rules: [03-Combat-Maps §A10](03-Combat-Maps.md).)

## 3b. Regions (World map)
The **Map** icon on the Hub opens the **World map** of the current Plane (board F12). Each region groups the maps, dungeon, and Trial Tower of one realm band.

| # | Region | Realms | Maps | Also here | Landmark |
|---|---|---|---|---|---|
| 1 | Mortal Valley | MO–QS | 1–2 | — | Village and bamboo |
| 2 | Azure Lake Province | FE | 3–5 | D1 Spirit Vein Cave | Lake pavilion under the moon |
| 3 | Thunder Spine Mountains | GC | 6–8 | D2 Tomb of Sword Saints, Trial Tower | Lightning-struck peak |
| 4 | Ghost Mist Wilds | NS | 9–11 | D3 Beast Valley | Misty forest |
| 5 | Sky Bridge Heights | SF | 12–14 | D4 Herb King's Garden | Bridge between peaks |
| 6 | Shattered Void Expanse | VB | 15–17 | D5 Void Labyrinth | Floating rock shards |
| 7 | Sword Tomb Abyss | MA | 18–20 | D6 Dragon Palace | Swords planted in a chasm |
| 8 | Heaven's Stair | GA | 21–26 | D7, D8 | Golden gate at the top |

A region unlocks when you reach its first realm, or its first map's range, whichever comes first. Regions above your next one stay hidden in clouds.

## 4. Dungeons
| # | Dungeon | Unlock | Focus | Milestone |
|---|---|---|---|---|
| D1 | Spirit Vein Cave | FE 1 | Ore, Spirit Crystal, stones | M1 |
| D2 | Ancient Tomb of Sword Saints | GC 1 | Technique manuals, weapons | M2 |
| D3 | Beast Valley | NS 1 | Spirit Beast Eggs, Beast Cores | M2 |
| D4 | Herb King's Garden | SF 1 | Rare herbs and seeds | M2 |
| D5 | Void Labyrinth | VB 1 | Dao Pattern Stones (reforge) | M2 |
| D6 | Dragon Palace | MA 1 | Dragon Blood, dragon pets | M3 |
| D7 | Heavenly Tribulation Pool | GA 1 | Thunder Essence, lightning gear | M3 |
| D8 | Immortal Cave Ruins | GA 5 | Immortal-rarity gear | M3 |
| — | Trial Tower (endless) | GC 1 | Weekly floor rewards, leaderboard | M2 |

## 5. Materials

### Mining (skill level → tier)
| Lvl | Ore | Tier |
|---|---|---|
| 1 | Copper Ore | T1 |
| 15 | Iron Ore | T2 |
| 25 | Spirit Crystal | T2–T3 |
| 40 | Thunder Crystal | T3 |
| 50 | Ice Jade | T4 |
| 60 | Starsilver | T5 |
| 75 | Void Stone | T6 |
| 90 | Dragon-Vein Jade | T7 |

### Woodcutting
| Lvl | Wood | Tier |
|---|---|---|
| 1 | Spirit Wood | T1 |
| 15 | Ironwood | T2 |
| 30 | Phoenix Parasol Wood | T3 |
| 45 | Moon Cassia Wood | T4 |
| 60 | Thunderstruck Peach Wood | T5 |
| 75 | Void Willow | T6 |
| 90 | World Tree Branch | T7 |

### Fishing
| Lvl | Catch | Tier | Rare catch (1–3%) |
|---|---|---|---|
| 1 | Silver Carp | T1 | Spirit Pearl |
| 15 | Spirit Eel | T2 | Spirit Pearl |
| 30 | Jade Koi | T3 | Moon Pearl |
| 45 | Lava Crab | T4 | Moon Pearl |
| 60 | Star Shrimp | T5 | Star Pearl |
| 75 | Void Angler | T6 | Star Pearl |
| 90 | Dragon Carp | T7 | Dragon Pearl |

### Herbs (Farming in Spirit Fields from GC; before that, map and dungeon drops)
| Farming lvl | Herb | Tier | Early drop source |
|---|---|---|---|
| 1 | Spirit Grass | T1 | Maps 1–3 |
| 5 | Spirit Rice | T1 | Map 2 |
| 15 | Fire Lotus | T2 | Map 4 |
| 30 | Purple Cloud Grass | T3 | Maps 5, 7 |
| 45 | Snow Lotus | T4 | Map 8 |
| 55 | Soul Lotus | T4–T5 | Map 10, D4 |
| 60 | Blood Ginseng | T5 | Map 13, D4 |
| 75 | Star Orchid | T6 | Map 16, D4 |
| 90 | Nine-Leaf Immortal Grass | T7+ | D4 (rare), Map 22 |

### Monster materials
- **Beast Core (T1–T9):** generic drop from every monster of that tier. Used in forging, pet food, and salvage.
- **Boss signature drops:** see the Maps table above. Bloods are used for Body breakthroughs and Tempering bursts.
- **Spirit Beast Egg (T1–T9):** from D3, plus a small chance from bosses.

### Special materials
| Material | Source | Use |
|---|---|---|
| Refining Stone | Salvage, D1 | Gear enhancement (with Spirit Stones) |
| Dao Pattern Stone | D5, rare boss drop | Reforging affixes |
| Thunder Essence | Tribulation wins, D7 | Lightning Tempering, tribulation gear |
| Manual Fragment | Bosses, D2 | Combine ×10 into a technique manual |
| Sect Merit | Sect activities | Sect shop |
| Event Token | Events | Event shop |

### Crafted & misc items (defined in their own files)
| Item | Defined in |
|---|---|
| All pills: gate pills, Marrow Pill, Insight/Qi/combat/pet pills | [07-Alchemy](07-Alchemy.md) |
| Baths: Medicinal, Purple Cloud, Snow Lotus Cold, Blood Ginseng, Thunder Pool | [02-Body](02-Body.md), [07-Alchemy](07-Alchemy.md) |
| Meals and pet food (Beast Chow, Spirit Beast Feast, Star-Grade and Dragon-Grade Beast Feast) | [08-Life-Skills](08-Life-Skills.md) |
| Seeds: "<Herb> Seed", one per herb | [10-Spirit-Fields](10-Spirit-Fields.md) |
| Incubator (egg hatching slot) | [09-Pets](09-Pets.md) |
| Rebirth Token (perk respec, event reward) | [12-Rebirth](12-Rebirth.md) |
| Swords (5 types, T1–T9 list, 12 legendaries), Sword Pavilion stock | [05-Equipment](05-Equipment.md) |
| Gear sets, tools, furnaces | [05-Equipment](05-Equipment.md), [08-Life-Skills](08-Life-Skills.md), [07-Alchemy](07-Alchemy.md) |

## 6. Currencies (from [03-Economy](../03-Economy.md))
Qi · Tempering · Spirit Stones · Jade · Karma · Insight · Comprehension · Sect Merit · Event Tokens.

## 7. Content File Map
| File | Covers |
|---|---|
| [01-Realms.md](01-Realms.md) | All realms, levels, gates, tribulations |
| [02-Body.md](02-Body.md) | Body stages, exercises, baths |
| [03-Combat-Maps.md](03-Combat-Maps.md) | Combat rules, all 26 maps, monsters, bosses, drop tables |
| [04-Dungeons.md](04-Dungeons.md) | All dungeons and the Trial Tower |
| [05-Equipment.md](05-Equipment.md) | Slots, rarities, affixes, named sets, enhance, reforge, salvage |
| [06-Techniques.md](06-Techniques.md) | Cultivation methods and combat arts |
| [07-Alchemy.md](07-Alchemy.md) | All pills and baths |
| [08-Life-Skills.md](08-Life-Skills.md) | Mining, Woodcutting, Fishing, Cooking, Forging recipes |
| [09-Pets.md](09-Pets.md) | All pets, evolution, food |
| [10-Spirit-Fields.md](10-Spirit-Fields.md) | Fields, Farming, seeds |
| [11-Quests-Achievements.md](11-Quests-Achievements.md) | Dailies, weeklies, achievements, titles |
| [12-Rebirth.md](12-Rebirth.md) | Rebirth flow, Karma perk tree |
| [13-Sect-Events.md](13-Sect-Events.md) | Sect, events, leaderboards |
| [14-UI-Tutorial.md](14-UI-Tutorial.md) | Screen-by-screen UI, onboarding, notifications, settings |
| [15-Cultivation-Grounds.md](15-Cultivation-Grounds.md) | Meditation Sites and Training Grounds unlocked from combat maps |
| [16-Planes-Ascension.md](16-Planes-Ascension.md) | All Planes (Mortal → Primordial), Ascension rules, release plan |
