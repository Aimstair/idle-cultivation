# 14 — UI, Onboarding, Notifications & Settings

> **Updated 2026-10-21 · Vessel Model v2** (spec: `design/screens/VESSEL-V2.md`). **This overrides boards F01, F02, F03–F05, F08, F61, F64 and F67 until they are redrawn.**
> - No cap on Max Qi / Max HP: each level/layer has a **cost** paid from current; breakthroughs can be **chained**.
> - **Tap the cultivator** (each tap = one second of the current rate, e.g. +96 Qi at "+96 Qi/s"; max 10 taps/s; updated 2026-10-21, was 0.5 s) replaces the Focus / Push holds. Karma perk *Steady Palm* raises tap gain. Accessibility: *Hold to auto-tap* (5 taps/s).
> - **No affordability indicator anywhere:** Hub shows only the Qi gauge (current / max, no HP pillar, no cost tick); Train shows the HP gauge (current / max, no cost tick, no cap line); plaques show only the destination ("→ Golden Core 5"), no glow. The cost appears only in the modals after tapping the plaque ("Qi 296K · cost 185K").
> - Tutorial: "**Tap** to open your meridians". Removed: the name-plate progress bar, the "Breakthrough ready" / "Body stage ready" notifications, the offline "Ready to break through" ribbon, the Routine "pool at cap" condition (and there is no "until the next breakthrough is affordable" condition either).
> - **2026-10-21 (later):** tap = 1 s of rate; no HP readout on the Hub; the profile block (portrait, name, realm) becomes one **scroll-shaped plate** (`art/ui/hub/plate_profile.svg`, being drawn); the daily tap quest is 500 taps plus a weekly 10,000; the Jade Shop sells **Auto-Breakthrough** (replaces the Karma perk Old Habits). Board F24 still shows *Old Habits* as an owned perk until redrawn.

> **Updated 2026-10-21 to match the final-look boards.**
> - The source of truth for every screen is now the final-look boards **F01–F71** (54 boards) on the canvas page *v1.0 screens · final look*. Where this doc and a board disagree, the board wins.
> - Removed: the always-visible top bar with square Mail/Menu icons, the Qi | Body sub-tabs, the "More" tab, bottom tabs, and the activity chip on every screen.
> - New: the Hub top bar and round fan **Menu** (F01, F66), the full side-rail lists, **Train** as its own activity screen (F02), the Character sub-nav (F30–F38), secondary-screen chrome, a design-system summary, and a board index (§0.1).
> - **2026-11-29 (user, after testing on a phone): the F01 board is superseded on these points** (the canvas is not redrawn): the Menu fan moved from the Hub top bar to the top of the right side rail, and the top row is spaced evenly (§1.2); the two side rails mirror each other (12 px edges, one 76 px step, §1.3); the cultivator is centred on the screen by its body, not its sprite box (§2.1, also Train F02); the Qi gauge stands beside the head with its reading on top (§1.8); the event lanterns moved to x 139 / 251 (§2.1); the Battle tile's zone chip is centred over its icon (§1.5).
> - Recorded decisions: Healing Pill auto-use defaults to 40%; Rebirth confirm = hold 2 s; the Starter Pack offer shows at most once a day; Daily Merit chests at 3/5 and 5/5; achievement ring tiers; Settings sections; Mail rules; the Unlock modal; toasts by importance tier (F71A seal stamp, icon + number gains, 2026-10-25); Memory Fragments I–IX from QC on; a failed roll spends the chance pills (decided 2026-10-21).

Portrait, one-handed. The main actions sit in the bottom half of the screen. There is **no navigation bar**. The **Hub** has side rails of illustrated icons, the round fan **Menu** at the top of the right rail. Every secondary screen has a round **back** button (§1).

Boards: https://claude.ai/artifact/6uwPXJEDkExMrk9tvCgooG (page *v1.0 screens · final look*). Sources and a PNG render of each board are in `design/screens/` (`<ID>_<Name>.dc.html` + `.png`). All visible text and control labels are listed in `design/screens/BOARDS-TEXT.md`. The sample save the boards use (Lin Yue, GC 4, Iron Bone 6, Thunder Peak Zone 2) is in `design/screens/SCREENS-BRIEF.md` §2.

---

## 0. Boards, design system and motifs

### 0.1 Board index
| Board | Screen | Section |
|---|---|---|
| F00 | Launch · splash, loading, ready | §2.0 |
| F01 | Hub (Cultivate) · visual target (launch event live: lanterns, a buff running) | §1, §2.1 |
| F01B | Hub · Active buffs sheet | §1.9 |
| F02 | Train (Body) | §2.1b |
| F03 | Realm Breakthrough (scroll) | §3.1 |
| F04 | Not enough Qi (warning) | §3.1 |
| F05 | Body stage breakthrough | §3.2 |
| F06 | Breakthrough · Realm reached | §3.1 |
| F07 | Breakthrough · Qi Deviation | §3.1 |
| F08 | Breakthrough · The Heavens refused (roll failed) | §3.1 |
| F10 | Battle · live sim | §2.2 |
| F11 | Combat settings | §2.2 |
| F12 | World map · Mortal Plane | §2.2 |
| F13 | Region map · Thunder Spine Mountains | §2.2 |
| F14 | Region map · Meditate filter | §2.8 |
| F15 | Stage map · Thunder Peak | §2.2 |
| F16 | Boss defeat · unlock storyboard | §2.2 |
| F17 | Dungeons | §2.2 |
| F18 | Dungeon cleared | §2.2 |
| F19 | Trial Tower | §2.2 |
| F21 | Heavenly Tribulation (pre-fight) | §3.3 |
| F22 | Tribulation · strike 4 of 6 | §3.3 |
| F23 | Rebirth | §2.5 |
| F24 | Past-Life Perks (Karma) | §2.5 |
| F30 | Equipment | §2.4 |
| F31 | Character overview | §2.4 |
| F32 | Item compare | §2.4 |
| F33 | Techniques | §2.4 |
| F34 | Bag | §2.4 |
| F35 | Cosmetics | §2.4 |
| F37 | Pets | §2.4 |
| F38 | Pet detail | §2.4 |
| F40 | Workers (life-skills home) | §2.3 |
| F41 | Mining (skill detail) | §2.3 |
| F42 | Alchemy furnace | §2.3 |
| F43 | Forge · Enhance | §2.3 |
| F44 | Spirit Fields | §2.3 |
| F50 | Shop · Featured | §4 |
| F51 | Shop · Jade | §4 |
| F52 | Starter Pack offer | §4 |
| F53 | Sword Pavilion | §2.7 |
| F54 | Quests (Daily) | §2.5 |
| F55 | Quests · Honours (achievements) | §2.5 |
| F56 | Ranks (leaderboards) | §2.5 |
| F60 | Routine editor | §2.6 |
| F61 | Offline return | §3.4 |
| F62 | Opening cutscene · storyboard | §5 |
| F63 | Character creation | §5 |
| F64 | Tutorial · first hold (now teaches **tap**, Vessel Model v2) | §5 |
| F65 | Memory Fragments (Past Life journal) | §2.5 |
| F66 | Menu | §1.4 |
| F67 | Settings | §8 |
| F68 | Mail | §2.5 |
| F69 | Unlock card (Routines) | §3.5, §6 |
| F70 | Ground unlocked | §3.5 |
| F71A | Toasts (seal stamp; F71 is the older layout) | §3.6 |

**Not drawn yet** (spec below stays the reference until a board exists): the Events screen, Sect (M3), Help, Support, the Ascension modal (M3+), the other skill-detail screens (Woodcutting, Fishing, Cooking: same layout as Mining F41), the Forge's Craft / Reforge / Salvage tabs, a Hub with active buffs or injuries, and the island preview for a dungeon or a ground.

### 0.2 Design system
The look is a premium mobile RPG menu set in Chinese martial-sect materials, not a web app. Full rules: `design/screens/SCREENS-BRIEF.md` §3; classes: `design/screens/_base.css`; palette and kit art: `art/ui/UI-STYLE-SPEC.md` and [08-Art-Bible §6](../08-Art-Bible.md). Don't copy values into other docs; point to those files.

| Part | What it is |
|---|---|
| **Materials** | Carved **rosewood** frames and panels, **gold** rims (rims, hero actions and currency only), **red lacquer** for the one big action, alerts and seals, **jade** for confirm / active / Qi growth, **parchment** for formal documents (scrolls, letters, reports, recipes). Qi cyan, HP red, Tempering violet and rebirth purple are meaning colours |
| **Type** | **Baloo 2** (800) with a thick dark outline (`.st`) for titles, labels on art, numbers and buttons. **Nunito** (700/800) for body copy, cream on rosewood or ink on parchment. **Ma Shan Zheng** brush hanzi for seals, the 突破-style action glyphs, place glyphs and ceremonial moments. Hanzi are decoration plus meaning; the English always says it too |
| **Kit frames** | `.win` (big window), `.card` / `.card.sel` (rows and tiles), `.parch` (parchment), `.btn` in red / gold / dark / off (disabled) variants, `.tab` / `.tab.on`, `.field`, `.banner` and `.ribbon` (section and reward headings), `.toast` |
| **Small parts** | `.seal` (vermilion two-hanzi stamp) and `.pseal` (red ink on paper), `.chip` (small gold-rimmed label), `.bdg` (red notification badge), `.bar` with `.qi` / `.hp` / `.jade` / `.violet` fills, `.slot` (rarity frame + item icon + count), `.rbtn` (round dark glyph button) |
| **Round kit buttons** | `btn_back`, `btn_close`, `btn_info`, `btn_plus`; toggles, sliders and checkboxes from the kit |
| **Art** | Painted backgrounds on every screen (a Cultivation Ground, battle layers or a map), dimmed, never a flat colour. Illustrated icons, not line glyphs. Rarity frames come from the kit (`rarity_*.svg`), never redrawn |
| **Motion** | Gentle loops only (a pulse on the ready action, bobs, halo spins, twinkles). All of it stops under Reduce Motion |
| **Shapes (no pills)** | No stadium "pill" shapes anywhere (user, 2026-11-29; `design/pill-redesign/PILL-REDESIGN.html`). Two families replace them, both painted kit shapes in `game/lib/app/ui/kit/shapes.dart`: **A · carved tablet** (`TabletBox`: chamfered corners, a press base under the face) for **every button**, main (jade confirm, gold buy / price, red, rosewood secondary, disabled grey) and small inline ("Go!", "Gear", "Claim", "Equip", a price strip on a shop tile, the routine presets, Skip); **B · hanging plaque** (`PlaqueBox`: squared body with gold end caps, like the Hub banner's rollers) for **info containers, chips, tags and reward lines** ("MO 5", "Grove Z3", "Boss awaits", the map selector "Misty Bamboo Grove · 三 ▾", timers, counts, the recovery chip). Costs and rewards inside them show the **item / currency icon + number** ("×500" with the Jade icon, the Lantern icon + "2,000"), never the word. Unchanged: round medallions and round back / close / info buttons, square seals, tabs, ribbons ("Best Value!", "Never returns"), panels and cards, item slots and their count chips, bars and gauges, the brush-stroke Continue bar (F09) and the big Breakthrough plaque. Keep a plaque's content at least 2 px clear of its caps (`padding ≥ 2`), and leave room for the caps (~10 px) in rows of chips |

### 0.3 Cultivation motifs (keep them consistent)
| Motif | Where | Meaning |
|---|---|---|
| **Seal stamps** (vermilion square with brush hanzi: 金丹, 铁骨, 天劫, 轮回 …) | Every secondary-screen header, realm and body stage, modals | "This is an official cultivation milestone" |
| **Ink-wash mountains + xiangyun clouds** | Hub scene, map edges, modal backdrops | The world outside your seclusion |
| **Body-stage ladder** (round stage medallions linked by a cord) | Train screen (F02) | Tempered stages done, the current one lit, the next one locked |
| **Hanging scroll** (wooden rods, paper body) | Realm Breakthrough (F03) | Formal, important decision |
| **Bagua dial** (trigram ticks around a ring) | Breakthrough success chance | Heaven's roll |
| **Incense-stick timeline** | Offline return (F61) | How the time "burned": Battle / Train / Meditate bands |
| **Jade treasure box** | Offline return, quest and mail rewards | The reward reveal |
| **Wheel of samsara** | Rebirth (F23) | Reincarnation |
| **Storm-eye + strike count** | Tribulation (F21, F22) | The strikes, with a survival estimate from current HP |
| **Rarity knots + element glyph badges** | Every item, site and map card | Double-encoded meaning ([08-Art-Bible §4](../08-Art-Bible.md)) |

### 0.4 UX patterns (all boards follow them)
- **The main action sits in the bottom half**, one-handed: one big plaque or round action, small round helpers beside it.
- **The hero action carries its destination** ("Breakthrough → Golden Core 5", "Temper Through → Iron Bone 7 · ~4 min").
- **Prices are always the button.** Locked things say exactly what unlocks them ("Defeat Thunder Hawk", "Reach NS 1").
- **Missing ingredients say where to get them** ("Need 1 Frost Qilin Horn: defeat the Frost Qilin · Frozen Abyss, Region 3 (GC 8)"), and the action greys out instead of failing.
- **Failure screens teach, they don't punish:** had vs needed on a bar, the exact injury effect and timer, "your level is safe", and three fixes.
- **Success screens reward:** a realm seal, the stat jumps, new paths as icons, the Memory Fragment line, and the consolidation bar.
- **Never a dead end:** every screen has back, and every "you can't" has a "go here".
- **Grounds show the effective rate** after element match (×1.20 → ×1.32), so a weaker-looking site can win.
- **Crafting screens share one layout:** the illustrated station on top, a recipe or node grid, one selected-item card (ingredients with owned/needed, success %, quality odds as a 4-colour bar), then one big round action with small round helpers (quantity, queue, repeat).

---

## 1. Global Layout

### 1.1 Three kinds of screen
| Kind | Screens | Chrome |
|---|---|---|
| **Activity screens** | Hub / Cultivate (F01), Train (F02), Battle (F10) | No back button. The **activity tiles** at the bottom move between them. Hub and Train share the Hub top bar; Battle has no top bar (§2.2) |
| **Secondary screens** | Everything else (maps, character, life skills, quests, shop, mail, settings…) | Header with back button, seal, title and currencies (§1.6). Full screen, painted background |
| **Modals and overlays** | Breakthroughs, unlock cards, offers, the Menu panel, offline return, toasts | The screen behind stays visible, dimmed. Close with a round × button |

### 1.2 Hub top bar (Hub and Train)
| Element | Behaviour |
|---|---|
| **Profile plate** (decided 2026-10-21): the portrait frame and name plate below become **one scroll-shaped graphic** (`art/ui/hub/plate_profile.svg`, being drawn), holding the portrait, name and realm. No progress bar | Tap → Character overview (F31) |
| **Portrait frame** (top-left) with the **realm seal** (金丹) hanging off its corner | Tap → Character overview (F31) |
| **Name plate**: brush name + English name ("林月 Lin Yue"), realm and level ("Golden Core 4"). The board's thin progress bar with % is **removed** (Vessel Model v2: there is no cap, and the game doesn't show how close the pool is to the next cost) | — |
| **Currencies**: Spirit Stones bar (48.2K), Jade bar (320) with a green **+** | Tap + (or Jade) → Shop, Jade tab (F51) |
| **Menu** (round fan icon, labelled "Menu"). **Hub:** the first icon of the right side rail (§1.3), no longer in the top bar. **Train** (no side rails) keeps it at the top bar's right end | Opens the Menu panel (§1.4) |
| **Next Goal** bubble (Hub only, under the name plate) | Red "Next Goal" ribbon, the main-quest step ("Defeat the Bamboo Viper King"), progress (2/3), the reward (×25 Jade) and **Go!**, which jumps to the right screen |

Long-press on the Qi/s readout (location ribbon) → rate breakdown (base, realm, method, Talisman ×, pills, rebirth ×…).

**Hub top row spacing (user, 2026-11-29; supersedes the F01 board, which crowds the plate, the bars and the fan into one row):** with the fan moved to the side rail, the row is spaced evenly on the painted edges: 14 px from the screen's left edge to the plate, 14 px from the plate's roller to the Jade coin, 14 px from the Jade **+** to the right edge. The two bars are 126 px wide (x 244–370) at y 16 and 52, so their hanging coins sit 4 px apart. Train keeps the board's row (bars 96 px wide at x 228, the fan at x 322). Code: `hubTopBar(menu:)` in `ui/kit/hub_bar.dart`.

### 1.3 Side rails (Hub)
Illustrated icons with a white outlined label underneath. Status shows as a red number badge, a "!" badge, a ribbon tag ("Best Value!", "FREE") or a timer chip ("1d 13h").

| Rail | Icons (top → bottom) | Opens |
|---|---|---|
| **Left: your journey** | **Map** (scroll) · **Alchemy** (cauldron) · **Gear** (helmet) · **Pets** (spirit cat) · **Mail** (sealed letter) · **Starter** (gift box, "Best Value!" tag) | World map (F12) · Workers and life skills (F40) · Equipment (F30) · Pets (F37) · Mail (F68) · Starter Pack offer (F52) |
| **Right: the world** | **Menu** (fan) · **Quests** (scroll + check) · **Shop** (jade and coins, "FREE" tag when the Daily Chest is ready) · **Event** (lantern, countdown chip) · **Rebirth** (samsara wheel) · **Ranks** (trophy) | Menu panel (F66) · Quests (F54) · Shop (F50) · current event · Rebirth (F23) · Ranks (F56) |

- Icons appear when their system unlocks ([00-Registry §1](00-Registry.md)). **Pets** unlocks at NS 1; before that its rail icon is greyed with a lock badge and the label "NS 1" (decided 2026-10-21). **Rebirth** appears at GC 1 and gets a gold ring when rebirth is worthwhile.
- **Geometry (user, 2026-11-29; supersedes the F01 board's right rail at x 312 with an 84 px pitch):** the two rails mirror each other. Icons are 64 px boxes 12 px from each screen edge (left x 12, right x 314), the first at y 90, one **76 px step** on both sides. An icon that carries a ribbon tag on top gets the tag's room above it so the tag never touches the label over it: +8 px for Shop's FREE tag and Event's timer chip, +14 px for Starter's tilted "Best Value!". The Next Goal sign is centred between the rails (x 87–303, 11 px clear of each).
- **Menu heads the right rail** (moved out of the top bar, 2026-11-29): the top-right corner is where the fan stood and where a menu is looked for, and as the first icon it never moves when Quests or Rebirth unlock below it. Same 64 px icon and label style as the other rail icons.
- From GA 5 an **Ascension** preview card appears beside Rebirth (requirements checklist: GA peak, Ascension Pill, Diamond Vajra Body, Final Tribulation). M3+, no board yet.

### 1.4 Menu panel (F66)
A framed panel over the dimmed Hub, with the 目录 seal, title "Menu · Settings, help and more" and a round × to close.
- **Profile card:** portrait, name, realm chip (GC 4), cloud-save status ("Cloud save linked · 2 min ago") and an **Account** button.
- **3 × 3 icon grid:** **Settings** (Sound · alerts · account) · **Help** (FAQ · guides) · **Support** (Write to the Elders) · **Journal** (Memory journal, F65; badge for new fragments) · **Cosmetics** (Robes & dyes, F35) · **Sword Pavilion** (refresh timer, F53) · **Sect** (locked: "SF 1 · M3") · **Events** (current event and its countdown; "No event right now" between events). The board's **Codes** (Redeem a gift code) tile is left out of v1.0 (no gift-code spec or backend; decided 2026-11-23), so the last row holds two tiles, centred.
- **Footer:** player ID chip with a copy button (7F3K-92QA), version chip (v1.0.0 (412)), and Privacy · Terms · Credits links.

### 1.5 Activity tiles (the main control)
Three big illustrated tiles at the bottom of **Hub, Train and Battle**, with exactly the same geometry on all three, plus the round **Auto** button (Routine) just above the Train tile.

| Tile | Icon | Chip above it | Activity |
|---|---|---|---|
| **Battle** | Crossed jian over a flame crest | Map and zone ("Peak Z2"), centred on the icon | Battle |
| **Cultivate** | Pink lotus | Site multiplier (×1.32) | Meditate |
| **Train** | Wooden training dummy | Ground multiplier (×1.25) | Train |

- A tile's chip (the Battle zone, a lock's realm) is **centred over its icon** (user, 2026-11-29; the boards hung it off the icon's top-right corner).
- The active tile glows and its label turns jade. Tapping a tile switches the activity **and** opens its screen. Locked tiles show a padlock and the unlock realm ("MO 5", "QC 1", see F64).
- One activity at a time ([02-Systems §0b](../02-Systems.md)). **Battle** drains HP and Qi and grows nothing: pools only base-regenerate there (10% rate). A small hint says so the first few times.
- **Where:** the location ribbon above the hero action names the place (Hub: "水 Moonlit Lake · +96 Qi/s ×1.32"; Train: "炼 Ember Hot Springs ×1.25"). Tapping it opens the Region map with the Meditate or Train filter on (§2.8). The default is your best usable site or ground.
- Tapping a tile manually **pauses the active Routine** ("Routine paused — Resume?").
- **Auto** (hourglass) opens the Routine editor (F60). Locked until FE 1. While a Routine runs it is labelled "Routine: <name>, running".
- Other screens switch activity through their own actions: **Battle here** (stage map), **Meditate here / Train here** (ground sheet), **Postpone & refill** (tribulation).

### 1.6 Secondary-screen chrome
- **Background:** a painted place that fits the screen (Alchemy → furnace ground, Quests → sect courtyard), dimmed, with a darker band behind the header.
- **Header:** round **back** button (top-left), the screen's **vermilion seal** (two hanzi), the title, and on the right either the currencies the screen spends (Spirit Stones, Jade with +) or one status chip ("38,420 power", "Resets in 6h 12m", "2 / 2 busy").
- **No bottom navigation bar.** The only bottom bar is the Character sub-nav (§1.7). Activity tiles appear only on Hub, Train and Battle.
- Back returns to the screen that opened it (crafting screens say "Back to Workers"; the Region map "Back to the Mortal Plane").

### 1.7 Character sub-nav (F30–F38)
The character screens share a bottom row of six round medallions: **Overview · Equipment · Techniques · Bag · Pets · Cosmetics**. The current one glows jade with a dashed halo. **Pets** shows a padlock until NS 1. They share the header pattern of §1.6.

### 1.8 Pool gauges (Qi and HP)
- **Hub:** one vertical **Qi** gauge beside the meditating hero (droplet crest), labelled **current / max** ("296K / 462K"). **No HP pillar** on the Hub. No glow, no cost tick. **Placement (2026-11-29; supersedes the F01 board's 206 px gauge beside the robe):** with the hero centred and the right rail at x 314, the robe and lotus reach x 320 below the shoulders, so the gauge stands beside the head and shoulders where the body is narrow: x 286–310 (its well x 289–307, ≥ 9 px clear of every robe's outline), y 240–346 with the droplet on top from y 218, 4 px clear of the rail. The reading sits above it, right-aligned to x 310, from y 180 (under the Next Goal sign). The first-use tap hint stays centred over the head and moves left (or shrinks) so it ends 10 px before the reading.
- **Train:** one tall HP gauge on the right, labelled current / max ("14.2K / 16.8K"), with the state label. **No cap line and no cost tick.**
- Every pool gauge teaches the Vessel Model: **bright fill** = current pool, **dim segment** = Max not yet refilled. Max has no cap; when the pool is full, the gauge rescales as Max keeps growing.
- **Refill boost look (2026-10-25):** while a pool is below Max it refills ×4 ([03-Economy](../03-Economy.md)), and its gauge shows it without any text: the fill runs a little brighter and a brighter, faster sheen sweeps up it (a 0.9 s pass every 1.6 s, white ≤ 50%, instead of the idle 1.3 s pass every 7 s at ≤ 22%). At full it eases back to the idle sheen over ~0.6 s. Hub Qi gauge and Train HP gauge (`PoolPillar`, `BarSheen(boost:)` in `ui/kit/ambient.dart`). **Reduce Motion:** no sweep, the refilling fill is just drawn slightly brighter.
- **State label:** **Refilling…** (current < max), **Growing…** (full, Max rising), **Injured**. There is no "ready" state: whether the pool covers the next cost is the player's guess (the cost appears only after tapping the plaque).
- **Rate readout:** on the location ribbon (Hub: "+96 Qi/s ×1.32") or a rate chip (Train: "+9.7/s ×3.75 ›", tap for the sources breakdown). Outside the matching activity it shows the base rate.
- **No spend marker** (Vessel Model v2): the gauges never show the next cost.
- **Tap to cultivate:** while Meditating (Hub) or Training (Train), each tap on the hero adds **one second of the current rate** (the number on the rate readout: at "+96 Qi/s" each tap gives +96 Qi), max one tap per 0.1 s, and floats a small "+N". The Karma perk *Steady Palm* adds +25% per rank. First-use hint: "Tap your cultivator to gather Qi faster" (Hub) / "Tap to train faster" (Train).
- **Battle** shows the fighter bars instead (§2.2). Screens that use the pools (Dungeons, Trial Tower, Tribulation, breakthroughs) show an HP / Qi panel with % and a warning ("64% · Meditate first").

### 1.9 Buffs and injuries
**Hub status row (F01, F01B; built 2026-11-23):** a small row under the profile plaque (x 40, y 67), clear of the rails and the Next Goal sign.
- **Buff chip**, shown only while a buff runs: the icon and time left of the buff that **ends first** ("18 m"), plus "+N" when more run. Every timed bonus counts: **buff pills** (Qi Gathering, Strength …), the **meal**, the **Jade / ad boosts** (Qi Surge, Tempering Surge, Fortune Charm, Artisan's Focus), the running **bath** and the **Monthly Jade Card** (+10% Qi while active). Events and the Fortune Wheel give no timed buffs, so nothing of theirs shows here.
- **Tap → Active buffs sheet** (F01B, the kit panel): one row per buff, the soonest to end first, with its icon, name, a **source tag** (Pill · Meal · Boost · Bath · Card), its effect ("+50% Qi rate", "×3 Tempering", "+15% ATK") and the time left. **Injuries** follow under their own red heading as debuffs (one row per type with its stacks, effect and the time until the last stack heals); tapping one opens the injury sheet.
- **Injury chip** next to it: **Qi Deviation** (cracked blue orb) and **Internal Injury** (cracked red heart) as a stack count ("×3"). Tap → every stack with its own 5-min timer, the combined effect ("Qi rate ×0.51, ATK −15%"), and **Use Meridian Mending Pill**.

On Train, active buffs sit in the medallion row (F02: Medicinal Bath "×3 · 18m") and only the injury chip shows. The Character overview shows "No injuries · all multipliers at full strength" (F31). Code: `game/lib/app/ui/screens/hub_status.dart`, the list in `game/lib/core/sim/buffs.dart`.

### 1.10 Icon-first rule
Buttons are **icons, not words**, wherever the icon is unambiguous (back, close, info, add to Routine, watch ad with a "+10%" / "×2" tag, claim ✓, go ›). Every icon has an accessible label and a long-press tooltip, and the tutorial introduces each rail icon the first time it lights up. **Text stays for the one hero action per screen** (Breakthrough, Temper Through, Attempt Breakthrough, Face the Heavens, Hold to Reincarnate, Enter, Brew, Claim all) and for numbers.

---

## 2. Screens

### 2.0 Launch (Board F00)
Every app start: **1 splash → 2 loading → 3 ready → Hub** (or the opening cutscene F62 on a first install). No ads or offers here. Built in `game/lib/app/ui/screens/f00_launch.dart` (route `/launch`), loading in `game/lib/app/services/boot.dart`.

| Frame | What shows | Rules |
|---|---|---|
| **1 Splash** (0 – ~1 s) | The 修仙 seal on ink (#1A0804). The first game frame grows the rest around it in place: ink-wash mountains and a pagoda, warm mist, slow golden rays, the gold wordmark and the corner frame | Android draws the seal natively the instant the icon is tapped (flutter_native_splash; the seal is 100 dp in the centre on Android 12+ and older, dark mode the same). The web shows the same picture as plain HTML (`web/index.html`: seal, wordmark, a thin shimmer) while the engine downloads, and fades it out on the game's first frame. No white flash anywhere |
| **2 Loading** (~1 – 3 s on a phone, longer on a first web visit) | Backdrop = the player's **current Meditation Site** (Humble Hut on a first install) with lanterns rising off the water, cranes crossing the moon, petals and mist. The seal flies up to the title; the hero (realm robe, worn dye) meditates inside turning qi rays and ripple rings. The window panel: banner **聚气 · Gathering qi**, the qi bar with sheen, a status line, the percentage, and a **诀** tip that changes every 7 s | The bar shows **real progress**: the save and settings (20%), then only the first screen's files: the launch art (ground, hero, rays, panel kit, 30%), the destination's ground, hero pose, portrait and Hub kit (35%), fonts, the first music track and bed and a few common sounds (15%). Everything else still loads when first needed. Shown at least 0.8 s. After 12 s: "Still gathering… slow connection". A required file that fails (web): "Can't reach the sect" + **Retry** |
| **3 Ready** | The hero turns gold, the rays brighten, the name plate (brush name), the chip "Name · Realm · Ground" and a breathing gold **入定 Tap to enter**; the version below | Shown **on the web always** (the tap also unlocks sound) and on the **first launch after install**; returning phone players skip it and fade straight into the game. A first install has no name yet, so only the button shows. The tap (anywhere) fades into the Hub, or the cutscene F62 on a first install. The offline return (F61) opens over the Hub as before; nothing opens over the launch |

Music: the title theme. Reduce Motion: rays, rings, petals, lanterns and cranes hold still and the frames cut at once. The board writes the traditional 聚氣 and 訣; the game uses the simplified 聚气 and 诀 because the brush font (Ma Shan Zheng) has no traditional forms.

### 2.1 Hub · Cultivate (Board F01)
The Hub is the Meditate screen and the home of the game.

| Element | Action |
|---|---|
| Top bar, Next Goal, side rails | §1.2, §1.3 |
| Hero meditating on a lotus over a stone dais, realm aura | Visual only. The aura and robe change with each major realm. **Centred (user, 2026-11-29):** the body (the lotus and crossed legs) sits on the screen's centre line x 195 for every robe. The sprites' boxes are uneven (long hair flowing to one side: the Qi Condensation lotus sat 16 px right of centre, the Mortal one 10 px), so the hero is placed by its measured body axis, not its box (`heroAxis` in `ui/kit/hero_image.dart`, written by `game/tool/hero_axis.py`). Train (F02) centres its hero the same way (the board's box sat 6 px left) |
| Qi gauge (current / max; no HP pillar) | §1.8 |
| **Location ribbon**: element glyph medallion (水), site name, "+96 Qi/s", × multiplier | Tap → Region map with the Meditate filter (§2.8) |
| **Tap the hero** (while Meditating) | Each tap adds one second of the Qi rate ("+96 Qi" at "+96 Qi/s"; max 10 taps/s), "+N" floats up. No hold, no cooldown |
| **Breakthrough** plaque (red lacquer, gold 突破 glyph, "→ Golden Core 5") | Always shows only the destination: no "×N ready", no glow, no red state. Tap: if current Qi ≥ the level's cost, the cost is spent (Max stays) and the next level shows; tap again to chain while the pool lasts. If Qi is short, it opens **Not enough Qi** (F04, §3.1), which reveals the cost. At level 9 it becomes **Realm Breakthrough** (F03) |
| **Auto** button and activity tiles | §1.5 |
| Activity hint | If the activity isn't Meditate: "Qi only grows while Meditating" + **Meditate now** |
| Buff and injury chips (under the profile plaque) | §1.9 |
| **Event lanterns** (while the launch event runs) | Two red lanterns hang by cords from under the Next Goal sign, either side of the head (x 139 and 251 since 2026-11-29, clear of the Qi reading and gauge; the board's x 292 is where the gauge now stands): decoration only, no tap; they sway (±4°, 3.6 s) and hang still under Reduce Motion. They show exactly while *Opening of the Mountain Gate* runs (Remote Config `event_start_yyyymmdd` + `event_days`, default 14) and are gone when it ends. The lanterns step aside while the first-use tap hint or the way-back chip shows under the sign ([13-Sect-Events §2](13-Sect-Events.md)) |

The cultivation method is changed in Techniques (F33); pills are used from the Bag (F34) or the buttons on the screen that needs them.

### 2.1b Train · Body (Board F02)
Train is its own activity screen, not a sub-tab. It has the Hub top bar and the activity tiles (Train active); no back button.

| Element | Action |
|---|---|
| Stage seal (铁骨) + "Iron Bone 6" + nine layer pips ("Layer 6 / 9") | — |
| **Tempering rate chip** ("+9.7/s ×3.75 ›") | Tap → sources breakdown (Training Ground, Ring stats, baths, stage, rebirth Body ×, injuries) |
| **Body-stage ladder** (left): Copper Skin ✓ · Iron Bone (current) · Silver Marrow (locked) | Visual progress |
| Hero training at the ground (Ember Hot Springs: a waterfall) | Visual. Tempered parts glow by stage |
| HP gauge (current / max, no cap line, no cost tick) and state ("Refilling…") | §1.8 |
| **Tap the hero** (while Training) | Each tap adds one second of the Tempering rate (max 10 taps/s). Hint "Tap to train faster". Replaces the board's **Push** button |
| **Medallion row**: the exercises (Stone Lifting M23, Waterfall Endurance M31, Iron Sand Palm M12; the active one is raised, ★ = focus bonus here), **Medicinal Bath** ("×3 · 18m" while active), **Beast Blood** ("×2" owned) | Tap an exercise to make it active. Bath: use one (×3 Tempering, 30 min). Blood: instant Tempering burst (heals first, then grows) |
| **Location ribbon** ("炼 Ember Hot Springs ×1.25") | Tap → Region map with the Train filter (§2.8) |
| **Temper Through** plaque (炼体, "→ Iron Bone 7") | Shows only the destination (the board's "~4 min" wait is removed). Layer breakthrough: spends the layer's cost from current HP (Max stays); layers can be chained. At layer 9 it becomes **Stage Breakthrough** (F05, §3.2). If HP is short: the same warning as Qi ("HP 40K · cost 52K", "HP to 1 + Internal Injury"), with **Train to refill** / **Healing Pill** / **Try anyway** |
| Activity hint | If the activity isn't Train: "Your body only grows while Training" + **Train now** |

### 2.2 Maps, Battle, Dungeons and Tower
| Screen | Elements |
|---|---|
| **World map** (F12; the **Map** rail icon opens it) | The current Plane as a tall scroll you climb upward: regions linked by a dotted path from **Mortal Valley** (bottom). Each region is a realm-seal medallion (开脉, 筑基, 金丹, 元婴…) with a name plaque ("Thunder Spine Mountains"), its realm band, and a check once cleared. A pin with your portrait marks your region ("GC · you are here"). The next region is visible but locked ("Reach Nascent Soul"). Later regions hide in clouds ("4 more regions beyond the clouds"). **Plane tabs** at the top: 凡界 Mortal Plane / 仙界 Immortal (locked). Back button top-left. Regions in [00-Registry §3b](00-Registry.md). *v1.0 (2026-11): regions 1-6 are playable; the region after the last open one shows locked and the cloud band moves up with it (the board draws it for region 4).* |
| **Region map** (F13) | Header: back ("Back to the Mortal Plane"), realm seal, region name, a subtitle ("GOLDEN CORE · 3 MAPS · TOMB · TOWER") and an info button. **Filter chips:** All · Battle · Meditate · Train (§2.8). The region's maps, dungeon and Trial Tower are **floating islands** linked by the path. Each map island has a name plaque, its element, **3 beads** (zones cleared), the zone progress chip ("Zone 2 · 16/20") and a **red 击败 seal** once the boss falls. Locked islands show the condition ("Defeat Thunder Hawk"). The dungeon island shows its entries ("Dungeon · 3/3 entries"). **Ground markers** sit beside the island whose boss unlocks them (§2.8). A chip at the top points to places further up ("↑ Trial Tower · Frozen Abyss") |
| **Island preview** (bottom sheet, F13) | Name, realm chip ("GC 2–6"), zone beads and progress ("Zone 2 · Cloud Nest · 16/20 wins"), the boss with element and type, what its defeat unlocks (next map + Cultivation Ground), **Enter ›** with the expected kills/min. Enter opens the stage map |
| **Stage map** (F15) | Its own illustrated climb (Thunder Peak: a storm mountain). Path from the **gate** through **Zone 1 → 2 → 3** (jade-disc nodes with 一 二 三; cleared nodes carry a red 击败 seal; your pin marks the current zone) to the **boss lair** at the summit (portrait medallion, "BOSS" tag, "Clear Zone 3 to challenge"). The map's **Cultivation Ground** sits beside the lair, sealed until the boss falls. A cloud-hidden teaser shows the next land ("Poison Marsh lies beyond"). The selected zone's card: name and progress ("16/20 wins"), its monsters with type (Swarm, Swift), drops, kills/min, stones/h, drops/h, **Battle here** and **+ Routine** |
| **Boss defeat unlock** (F16, animation ~3 s) | 1 **The seal falls** (0–0.8 s): the boss portrait cracks, a giant red 击败 seal slams down (scale 2.6 → 1, 160 ms), 8 px shake, ink splatter, gong, heavy haptic; a red banner drops in. 2 **The path ignites** (0.8–1.8 s): golden Qi runs from the lair along the path into the clouds; the sealed ground breaks open ("Ground unlocked"); the last bead fills. 3 **The clouds part** (1.8–3.0 s): pull back to the Region map; clouds blow apart; the next island rises with dust and its lock shatters into gold shards. 4 **New land revealed** (3.0 s+): a scroll with the new map (realm band, element, boss), the ground unlocked, the first-clear reward and the signature drop; **Travel there** / **Keep farming** (stays in Zone 3 with the boss on its 10-min respawn). A region's **last** boss replays beats 2–3 on the World map. Skippable after the first time; Reduce Motion cross-fades |
| **Battle view** (F10) | Decided 2026-10-19; live reference: canvas board **★ Battle · live sim**. **No top bar** on this screen (§1.1). **Top:** map-name plaque (element glyph, map name, current zone numeral; opens the stage map) on the left, combat-settings button on the right. **Zone progress rail**, centred below them (not a plain bar): a flaming Qi pearl, a carved rosewood rail whose gold channel fills with wins, a gold plaque riding the tip ("Moon Pier · 16/20"), and four medallions hanging from it: 一 二 三 (jade = cleared, glowing gold = current, bronze = ahead) and the boss face (greyed while locked, pulsing red when open, red 击 stamp once beaten). **Stage:** hero in the left third, enemy in the right third, open ground between them for the lunge and VFX ([08-Art-Bible §8](../08-Art-Bible.md)). Each fighter has a nameplate over its HP bar: hero = realm seal + name, monster = element glyph + name. The hero's HP bar has a tick at the retreat point, with a thin Qi bar under it. Boss fights add a wide boss HP bar under the rail. Damage numbers (they rise beside the hero and on the enemy's body, stopping short of the nameplates and the boss bar), combat-art banners, loot pops. *(2026-11-29, user: the 2 × 2 readout pills are removed; kills/min, stones/h and drops/h stay on the stage map's zone card, F15.)* **Combat-art row** (right under the fighters) (the equipped arts; 2 slots at FE, slot 3 shows locked until SF): a medallion pops when its art is cast, then a dark veil drains downward through the cooldown with the seconds left in the centre; a gold pulse when ready; a Qi-cost chip; fully veiled when Qi is below the cost or the Qi floor. **Boss button** at the end of that row: the locked shield (`node_boss_locked`) with the boss name until Zone 3 is cleared, then the red shield with **Challenge**, then a respawn countdown after a kill (the tag stands clear under the shield's point). **Loot panel** (2026-11-29, user; fills the space down to the activity tiles): header = "Loot", then icon + number only: this session's kills (sword icon) and the retreat ETA "~14m" (red retreat arrow; time until HP reaches the retreat point, from current HP, damage taken, healer pet/pill healing; a dungeon run shows its time left with a stopwatch instead). Below, **3 rows of 5 slots** (kit item slots, newest first): items in their rarity frames and the **currencies** the fights pay as icon slots (Spirit Stones every kill, first-clear Jade, event Lanterns), each stacked for the session with a compact "×N" count ("×5.2K"; icons, not words). The **Auto** (Routine) button, and the activity tiles with exactly the hub's geometry. **No zone selector here:** zones advance automatically (20 wins clears a zone, [03-Combat-Maps A9](03-Combat-Maps.md)); to farm a specific zone, choose it on the stage map (**Battle here**). No status line: a retreat shows as a banner over the hero ("Retreat · Train to full"; progress kept). A **death or lost fight** shows a red banner ("Defeated · Moon Pier back to 0/20") while the rail's gold channel drains back to empty: the zone restarts from its first fight ([03-Combat-Maps A8](03-Combat-Maps.md)) |
| **Combat settings** (F11; the settings button in Battle view) | A panel over the Battle view with the 战法 seal, "Thunder Peak · applies to every map". **Retreat point** slider (10–90% HP, default 30%): *"Retreat point: the HP % where your cultivator stops fighting to avoid dying."* **Resume point** slider (default **100%**, must be above the retreat point): *"Resume point: with a Routine, your cultivator Trains back up to this HP before fighting again."* **Qi floor** slider (0–100%, default 25%): *"Combat arts stop below this Qi. Set to 100% to never spend Qi in battle."* **Healing Pill auto-use** slider (default **below 40% HP**), with "Restores 30% Max HP. 12 in your pouch · refill at the Alchemy furnace." **Labyrinth paths** toggle (v1.0, shown once the Void Labyrinth is open; no board): "Auto-pick" (default) or "Choose myself", which makes the Battle view show a fork panel after waves 3 and 6 (Treasure / Rest / Shortcut, auto pick in 10 s; content/04-Dungeons D5). **Healer pet** line ("Pet heals ~X HP/min", or "none yet · Pets unlock at Nascent Soul 1"). Footer estimate: "Retreat in ~14 min · 7.2 kills/min at these settings" |
| **Retreat to recover** (F10 → F02; 2026-10-25) | When HP falls under the retreat point the sim switches to Train at once (Meditate for a Mortal Body); the screen follows in a short scripted move (app side only, `lib/app/play_view.dart`): a **warning beat** on Battle (0.9 s: the hero's HP bar pulses red twice with a red glow, a soft red vignette, the hero flushes red then lifts and fades into a pale qi mist, and the setback strip **傷 Low HP · retreating**), then an **ink wipe** sweeps left → right (0.5 s; brush-lobed edge, a paler wash ahead, gold qi dust), the screen swaps under the ink with a **養 Recovering** seal (**調息 Resting** to the Hub), and the ink passes on (0.55 s): 2.15 s in all. **On Train** (or the Hub): the **recovery chip** under the header (rosewood plaque, 養 seal, "Recovering · 63%", "Back to battle at 80%", a thin HP bar from the retreat point to the resume point with the refill-boost sheen) and a gold **resume tick** on the HP gauge. At the resume point the chip turns gold (**戰 Back to battle!**, 0.35 s) and the same wipe runs right → left back to Battle (**戰 To battle!**; 1.45 s). A lost fight shows its 敗 strip instead of 傷. A tap on Battle during the beat cancels the move; Reduce Motion: the warning holds 0.7 s still, then the screen swaps with no wipe; debug speed ×100 swaps at once. Music follows the screen (Train's ground music while recovering) |
| **Boss entrance** (F10; 2026-10-25) | Every boss fight opens with an entrance (`ui/screens/boss_intro.dart`, 3.4 s): the battle dims, an **ink band** rolls in across the stage to war drums (`stg_boss_intro`), a vermilion glow swells, the boss's **silhouette** rises out of the ink rimmed in red (0.6 s) and **resolves into colour** (1.7 s), the **name plate** (region banner, boss name, "Boss of Thunder Peak" over it; "Guardian of …" for a dungeon boss) slides up (1.9 s) and the **首領 seal** stamps onto its left end with a gold ring on the gong (2.3 s); the fight starts at 3.0 s while the entrance fades out. **Tap to skip** after the first second (0.3 s fade, the drums cut with a 250 ms fade). The boss button starts the fight only when the entrance ends; a boss that steps in by itself (Auto-Advance, Boss Farm respawn, a dungeon's boss wave) waits under its entrance (the sim holds ~3 s). The boss music crossfades in as the fight starts. Reduce Motion: one still frame until the fight |
| **Dungeons** (F17; from the dungeon island) | Header: 秘境 seal, title, region subtitle, Jade. **Weekly modifier strip** ("Elemental Surge · Metal this week: Metal monsters +30% ATK · +20% materials (sweeps too)") with the two daily extra-entry counters: by ad (0/2) and by Jade ("+1 entry 20 · 0/2"). **One card per dungeon:** art thumbnail, realm chip, element, boss and its gimmick, the loot icons with the selected tier's multiplier, the first-clear reward, a **tier selector I–V** (stars per tier; locked tiers show the realm, "GC 5"), entry pips (3/3), a watch-ad **+1** button, **Sweep** (highest cleared tier) and **Enter** (selected tier, red). Locked dungeons show their conditions ("Tomb Tier II cleared", "Reach NS 1"). **Pools panel** at the bottom: HP and Qi with % and a warning below 70% ("64% · Meditate first"). Footer: "Entries reset 04:00 · Secret Realm Weekend: +1 free entry each". *v1.0 (2026-11): open dungeons show full cards and the next sealed one its strip; with three open dungeons (D1-D3) the list scrolls. The art behind the list follows the selected card.* |
| **Dungeon cleared** (F18) | 通关 seal, run time, stars (waves cleared, under 90 s, over 50% HP left), loot with the modifier applied, a **首通 first-clear** card (guaranteed rare + Jade), your pools after the run, entries left. Actions: **Again** (1 entry) · **Sweep ×1** · **Back to Dungeons**. "Sweep = full rewards, no bonus" |
| **Trial Tower** (F19; from the tower island) | Header: 试炼 seal, title, weekly reset timer. Current **floor** with best this week and checkpoint, "Floor power ×1.08 each". **Next floor** preview (type, element, foes, VS card), recommended power vs yours with a risk tag (Safe / Risky). **Weekly chest track** by highest floor (claimed on reset, values in [04-Dungeons](04-Dungeons.md)). Leaderboard chip ("#41 · Golden Core bracket", Tower Lord frame for top 10). Pools panel. **Challenge Floor N** (one fight) and **Climb until a loss**. Footer rules: every 10th floor restores 30% HP and Qi; a loss gives Internal Injury (5 min) |

### 2.3 Life skills (from the **Alchemy** rail icon)
| Screen | Elements |
|---|---|
| **Workers** (F40) | Header chips: workers busy ("2 / 2 busy"), "Offline 8 h cap". **Worker cards 1–4:** skill icon, job ("Mining · Thunder Rock"), tool or furnace and queue, output/h and XP/h, a ring timer for the current action, › to reassign. Locked workers say how to get them (Worker 3: "Reach Nascent Soul 1"; Worker 4: "Reach Mahayana 1" or "Immortal Cave ›"). **Life skills** banner, then one row per skill (Mining, Alchemy, Forging, Woodcutting, Fishing, Cooking, Farming) with level, XP bar, status chip ("Worker 1", "Idle", "Fields · 1 ready") and › to its screen. Footer: "Workers keep going whatever you're doing." |
| **Skill detail** (Mining F41; same layout for Woodcutting and Fishing) | Header: tool chip ("Iron Pickaxe −8%"), skill level + XP bar, "+75 / swing". **Active node card** (node art, worker, action time with the tool, output/h, rare drop and XP/h, ring timer). **Focus** toggle: Main yield / Rare yield ("rare ×2 · −40% ore"). "Next tool: Forging 30". **Node list:** each node with level, time, XP, rare drop and output/h; status chips ("Queued ×200", "Mining now"); locked nodes show the required level. **Mastery perks** strip (25 · 50 · 75 · 99). Bottom: the big round action (pause / reassign) and **Queue** (2/3) |
| **Alchemy furnace** (F42) | Header: furnace chip ("Bronze Furnace") and upgrade chip ("Spirit Furnace · 300K ›"). Level + XP bar. **Fuel** toggle (auto-fuel: "Ironwood ×3 a brew · +4% / +2%"). The furnace art with the current brew ring ("4 / 10 · 5:12"). **Recipe grid** (gate pills marked 关, owned counts, "Brewing" tag, locked recipes show the Alchemy level). **Selected recipe card:** gate tag ("Gate · GC 9 → NS"), brew time, level + XP, ingredients with owned / needed, success % ring with its sources, **quality bar** (Low / Mid / High / Perfect %), and the missing-ingredient line with › to its source. Queue strip. Bottom: quantity − ×1 +, the big round **Brew** (greyed: "missing 1 ingredient"), **Queue**, **Repeat** |
| **Forge** (F43) | Header: 锻造 seal, Spirit Stones, Refining Stones, "Forging 28 · +10 XP a strike". **Tabs:** Craft / Enhance / Reforge / Salvage. **Enhance:** the selected item (+6 → +7, cap by realm "+10 at GC"), Damage × before → after, the cost (300 stones · 5 Refining Stones), success % ("80% · +10% per miss"), the failure rule ("keeps your +6; the Refining Stones are used; half the Spirit Stones come back"), the equipped-gear strip to pick from, an **Enhancement transfer** card (20% of the cost; the old blade drops to +0). Actions: **To +10** · **Strike** · **Transfer** |
| **Spirit Fields** (F44; from the Farming row) | Header chips: Pill Residue, seeds. Farming level + XP bar. **3 × 3 plots** on terraced earth: each shows its crop, a growth ring or "Harvest!", and its timer; empty plots show **Plant**; locked plots show "Farming 25" and the stone price (2M … 200M). A line explains cross-pollination odds. **Store** row (herbs; "crops never wither"). **Seed pouch:** tap a seed, then a plot. Bottom: **Plant all** · **Tend all** · the big round **Harvest** (badge = ready plots) · **Fertilize** (Pill Residue) |

### 2.4 Character (from the portrait, **Gear** and **Pets**; sub-nav §1.7)
| Screen | Elements |
|---|---|
| **Overview** (F31) | 修士 seal, "Character". Hero card: realm seal, name, "Golden Core 4 金丹", "Iron Bone 6 铁骨", **Combat Power**. **Title** row (称号, "Core Disciple +1% Qi · +1% HP", tap to change). **Stats:** HP and Qi (current / max), ATK, DEF, SPD, Crit, Dodge, Crit Dmg, element and what it beats. **Multipliers:** Qi rate ×, Tempering ×, Damage ×, Spirit Stones ×, Life skills ×, each with its sources (the current site or ground, method, Talisman, title, rebirth, school…). Injury line ("No injuries · all multipliers at full strength") |
| **Equipment** (F30) | Header chip: power. **Loadout tabs** under the header: **Meditate · Battle · Tribulation** (one tap to switch, long-press or a tap on the worn one opens its sheet: rename, *Save what I wear here*, *Wear this set*, and with *Prepared Mind* the activities it follows; rules in [05-Equipment § Loadouts](05-Equipment.md#loadouts)). The hero stands in the middle; **Sword** slot top-left (Damage × in large text, name, type chip, trait), **Robe** top-right, **Bracers** and **Boots** below, each with + level and stats. **Set bonus** chip ("Thunder Hawk Regalia 2/6 · +3% Crit"). **Accessory cards:** Talisman, Ring, Pendant, each with rarity and tier, "2 of 3 stats", and each rolled stat with a bar showing where it landed in its range. **Prioritise** chips (Qi / Body / Damage / Stones) and **Auto-equip best** |
| **Item compare** (F32, a card over Equipment or Bag) | Item name, slot, tier, level, rarity, NEW tag, where it dropped, the realm requirement. **Rolled stats** with each one's place in the rarity range. **Compared with equipped:** stat-by-stat deltas, including stats gained (new) or lost. A plain verdict ("Body loadout: +1,314 Max HP, slower Tempering by 1.5%. Better for Battle, not for Train"). Lock and Reforge icons. **Equip** · **Enhance +1** (price) · **Salvage** (what it returns) |
| **Techniques** (F33) | Header chips: Comprehension and manual fragments ("7 / 10"). **Cultivation method** card (element, tier, bonuses, Comprehension level + bar; slot 2 locked "VB 1"). **Combat-art slots** (cast in this order) with cooldown and Qi cost chips; slot 3 locked "Reach SF 1". **School** line ("Metal school 2 of 3: equip only Metal arts for +10% damage and Qi", **Show Metal**). **Arts / Methods** tabs with "7 of 26 learned", a manual grid (E = equipped, level, locked ones name the boss that drops them). Selected art card: level, effect, Qi cost, cooldown, level-up cost |
| **Bag** (F34) | Header: slots used ("62 / 90 slots"; capacity per [05-Equipment](05-Equipment.md): 50 + 10 per realm). **Tabs:** Gear · Materials · Pills · Eggs, a sort button. Grid with rarity frames, + levels, E (equipped), NEW tags, lock icons. **Auto-salvage** rule strip ("On · Spirit and below · T1–T2 · keeps set pieces and locked items"). Selected item card with its stats vs equipped: **Equip** · **Details** · **Salvage** (what it returns) |
| **Cosmetics** (F35) | Header: currencies. **Tabs:** Robes · Auras · Trails · Frames · Pet skins (locked, M2). **Your look:** Male / Female preset, what you wear ("Royal Blue · GC aura"), "Robes change with each realm; the dye stays." The hero there wears the current realm robe in the worn dye. **Robes** tab: the **Robe dyes** grid ("3 of 8 owned · Jade dyes are yours for every life"; each card shows the hero's own realm robe in that dye) and the **Robe sets** row (a full outfit over the realm robe, with a **Show realm robe** toggle). **Auras** ("Your realm aura is always free"). **Trails** (the slash and Flying Sword colour, previewed on a test swing). **Frames** (portrait frame + name plate, previewed as on the Hub and leaderboards). Every card: Wearing / Equip / price / event or achievement source; event-only items carry a vermilion **Never returns** tag. "Cosmetic only. Never stats." Prices in [05-Monetization](../05-Monetization.md) |
| **Pets** (F37) | Header: Beast Cores. **Active** pet card (fights beside you): name, level, rarity, stage, element, bond. **Passive slots** (slot 2 "Reach SF 1", slot 3 "Reach VB 1"). Role card ("Healer · every 8 s heals 7.5% Max HP ≈ 17.5K HP/min in battle. Pushes back your retreat point"). **Roster** ("7 of 20") with the incubator timer, Evolve! tags, silhouettes for undiscovered pets with their source. **Capture pity** strip ("Sand Wyrm 61 / 300 · ×2 at 100") |
| **Pet detail** (F38) | Name, element, rarity, bond (2 / 5, "+20% passive"). **Evolution line** (Stage 1 → 2 → 3) and where it came from. Role tabs: Active / Passive / Rest. Level + XP bar, stage cap. Assist and passive effects. **Feed:** food grid with owned counts and XP, quantity, **Feed** and **Max**. **Evolve** card with its requirements (level, Beast Cores, a rare item with its source) |

**Spacing on the Character screens (as built, 2026-11-29; `screens/character_common.dart`).** One set of rules for all six tabs and Pet detail:
- **8 px clear between sections** on screen (cards, windows, rows of controls), and 8 px between the last section and the sub-nav ledge. The kit frames draw their edge about 2 px inside their box, so two framed boxes sit 3.5 px apart in code.
- **The same padding top and bottom inside a container.** In a titled window (Stats, Multipliers) the content starts 10 px under the banner's foot and ends 10 px above the inner rim. Nothing sits under a banner.
- **A label sits 4 px above its value, and a title 4 px above its body text.**
- **Overview:** the Title row clears the realm seal on the portrait, and the name plate clears the portrait frame. The Stats window is as tall as its rows. The Multipliers window fills the rest and scrolls when a save has more sources than it holds, with its padding bands fading the rows in and out.
- **Techniques:** the cultivation-method card is 108 px tall, with 4 px between label and name and 6–7 px between name, chips and the level bar. The sections below it reflow. The library rows leave room for a locked manual's source name on two lines. The art slots show their cooldown and Qi chips side by side under the medallion. The selected card's chips are a Qi drop with "2% · 924K" and a clock with "3.4 s" (icons over words).
- **Pet detail:** the Spirit Stones requirement is shown as the stone icon and the amount.
- **The sub-nav medallions** keep 5 px between their tap areas.

### 2.5 Other Hub destinations
| Screen | Elements |
|---|---|
| **Quests** (F54; Quests rail icon) | 任务 seal; header chip "Resets in 6h 12m", with the round **login calendar** button left of it (badge "!" while today's gift is ready; opens F72). **Tabs:** **Daily** · **Weekly** · **Path** · **Honours** (achievements), with badges. **Daily Merit** track ("3 / 5 done", **Reroll · 1 free**): a **jade chest at 3/5** and a **gold chest at 5/5** ("+20 Jade · +1 Weekly pt"); a ready chest says "Open!". Quest rows: icon, name, progress bar, reward slots, then a round **›** (go there) or **✓** (claim); claimed rows grey out under a red stamp. **Weekly** tab: the weekly quests ("Tap your cultivator 10,000 times") above the **Weekly Chest** row ("4 / 7 · Next at 6 pts: Spirit Beast Egg (T3) · 1 pt per full day"). **Path** card on parchment (chapter, step, progress pips). **Claim all** (count badge). Rules in [11-Quests-Achievements](11-Quests-Achievements.md) |
| **Login calendar** (F72A–F72C; opens by itself once a day while a claim is open, after the offline return; also from the Quests header) | 签到 seal, gold chest, ribbon title. **Newcomer** (F72A): "Seven days of gifts · Day 4 of 7", six day cards (claimed ones stamped, today glowing jade with a "Today" chip) and the wide **Day 7 · Grand gift** card (Earth Jian + 100 Jade). **Monthly** (F72B): "Cycle 2 · Day 12 of 28", a 7 × 4 grid (big days 7/14/21/28 in gold, day 28 shows "Pick"), a **Today** card (reward, next big day) and **Claim Day 12**. **Day 28** (F72C): two choice cards (Spirit Beast Egg of your tier **or** the first Jade robe you don't own) with "+ Jade ×60". After the claim: "Next gift in 6h 12m". Rules in [11-Quests-Achievements §6](11-Quests-Achievements.md) |
| **Honours** (F55; the fourth Quests tab) | Header chip: "+31% Qi from achievements". Category chips: All (47/83) · Cultivation · Body · Rebirth · Combat · Gear · Skills · Collection · Social. Rows: medallion icon in a **ring whose tier shows the bonus size** (bronze ≤3%, silver 4–9%, gold 10–19%, jade ≥20%), name, goal, progress, bonus and its kind (PERMANENT / BREAKTHROUGH), **✓ Claim**; claimed rows show "+x% Qi active" under a stamp; locked ones show what they need ("Nascent Pill + Tribulation II"). Footer: "Achievement bonuses are permanent and survive Rebirth. All of them together reach +300% Qi." |
| **Ranks** (F56; Ranks rail icon) | 天榜 seal. Scope chip (Global) and **tabs: Realm · Power · Trial Tower**. Season line ("Season 3 · ends in 12d 4h") and rewards. **Top-3 podium** with portraits, then rows #4 onward (name, title, realm chip, score), your row pinned at the bottom ("#1,284 · ▲36 today"). Footer: cloud-validated saves only; "Friends filter arrives with Sects". Rules in [13-Sect-Events](13-Sect-Events.md). **As built:** a season line per tab (Power "Season N · ends in …", Trial Tower "This week · resets in …", Realm "All-time"). The top 50 scroll under #4–8. A card replaces the podium while the first answer loads, when offline with nothing cached, and on an empty board; your row then shows your own score. A cached answer shown offline adds "· offline" to the season line. Each board refreshes when the screen opens and at most every 5 min. Tapping your row opens the **name sheet** (the name on the boards is the hero's name, so a rename renames the hero everywhere). **Rename rule (2026-11-23):** the name picked at creation (F63) is free and so is the **first rename** after it; every later rename uses one **Name Talisman** (Jade shop, 150 Jade; [05-Monetization](../05-Monetization.md)). The sheet says which applies under its text: "Your first rename is free", "Uses 1 Name Talisman · you have N", or "Needs 1 Name Talisman · you have none" with a **Buy [Jade] 150** button in place of Save. The new name is checked by the server first; only when it is accepted is the free rename or the talisman used (a refused or offline answer costs nothing; sending the same name again is free). This sheet is the only place a name changes after creation. A refused name shows "Name hidden · tap to change"; a flagged upload shows "Checking your latest progress". Board fixtures: F56, F56R, F56T, F56O (no server), F56N (name sheet, free rename), F56NT (2 talismans), F56NB (none: Buy) |
| **Mail** (F68; Mail rail icon) | 书信 seal; header chip "3 unread · 3 to claim". **Letter list:** sender icon, title, sender, **expiry timer**, attachment icons, red unread dot; claimed letters grey out with a stamp ("claimed 12 days ago"). The open letter is a **parchment**: title, sender and date, body, **Attachments**, "Expires in 6d 11h", "**Unclaimed letters vanish with their gifts.**", **Claim**, a signature seal, and the page count ("1 of 4"). **Claim all** (count badge) at the bottom |
| **Memory Fragments** (F65; Menu → Journal, or the line on Realm reached) | 前世 seal, "Past Life journal · one memory per realm", "4 / 9 Remembered", "Next: reach Nascent Soul". One card per fragment, **I–IX from Qi Condensation (凝气) to Great Ascension (飞升)**: realm seal, number and realm, the line. The newest is open (title, full text, "Remembered at the Golden Core breakthrough", **Replay memory**, the Path chapter it starts). Locked ones say "Reach <realm> to remember". "The last memory waits beyond Ascension." Lines in [01-GDD § Story](../01-GDD.md) |
| **Rebirth** (F23; Rebirth rail icon) | 轮回 seal, "Reincarnate? · Nascent Soul 9 · Silver Marrow 9", life chip ("Life 3 · 14 d"). The **wheel of samsara** with the hero, and the advice tag ("Great time · next level takes 6 h"). **You will gain:** Qi rate × (now → new, +gain, from which peak), Body ×, Karma (with the new balance). **This life / Next life** bars ("Back to Nascent Soul 9 in ~7 days · Soul Formation would give +2.61×"). Two columns: **Your soul keeps** (gear, swords, inventory · techniques, pets, fields · life skills, mastery · Jade, achievements, titles · Routines, retreat points · the kept share of Spirit Stones) and **Left behind** (realm, level, both pools · body stage, layers · the rest of the Spirit Stones · maps, grounds, dungeons · buffs, tower floor · injuries cleared). **Hold to Reincarnate** (gold plaque; hold **2 s**, the fill shows progress; "Begin the next life · Life 4"). **Not yet**, and a warning chip when rewards are unclaimed ("2 quest rewards unclaimed · Claim ›"). Rules in [12-Rebirth](12-Rebirth.md) |
| **Past-Life Perks** (F24; from Rebirth) | 因果 seal; Karma chip (available; earned · spent · life). **Branch tabs:** Dao · Body · Fortune (ranks owned). Perk tree nodes with rank and cost; locked nodes name their prerequisite. Selected perk card (rank, prerequisite, effect, what it opens). **Learn · N** and **Respec** ("free once, then 200 Jade"). Footer: "Karma never resets and Jade never buys it" |
| **Event** (Event rail icon; Menu → Events) | Not drawn yet. The rail icon shows the countdown ("1d 13h"). At launch: **Opening of the Mountain Gate** (开山大典): Lantern count, the exclusives with their "Never returns" tags, a link to the event shop (Shop → Events) and to the Fortune Wheel. Content in [13-Sect-Events](13-Sect-Events.md) |
| **Fortune Wheel (event)** (F59) (from the Event screen; M2) | . The **wheel** with each segment's prize and **odds** printed on it; the **token count** ("Tokens 3"); **Spin ×1** and **Spin ×10** (when tokens run out the button shows the Jade price, 20 per spin, and "Jade spins today 4 / 30"; in Belgium and the Netherlands the Jade price never appears); the **milestone track** under the wheel (10 · 25 · 50 chase item · 100, current count "Spin 37 / 50"); an **Odds** button that opens the odds sheet (every prize and its exact chance) and is reachable before the first spin. Rules in [13-Sect-Events](13-Sect-Events.md) |
| **Sect** (Menu → Sect, from SF 1, M3) | Not drawn yet. Shown locked in the Menu ("Locked · SF 1 · M3") |

### 2.6 Routine editor (Board F60; unlocks FE 1)
Opened from the **Auto** button beside the activity tiles. 功课 seal; header chip "Running · loop 3".
| Element | Action |
|---|---|
| **Routine name** field (tap to rename) + "Steps 3 of 3 unlocked" | — |
| **Start from a preset** chips | **Grind & Grow** (Battle until HP < retreat point → Train until HP full → Meditate 1 h), **Body Focus** (Battle → Train to full → Train 2 h), **Pure Cultivation** (Meditate until Qi full → Train until HP full, no Battle) |
| **Step cards 1–3** (4–5 with the Karma perk *Disciplined Routine*; step 4 shows locked with its perk) | Each: the activity tile icon and name, a **location** chip (map & zone, Meditation Site or Training Ground with its × and ★ for your best; defaults to the best usable) and an **until** chip: *HP below X%* (= retreat point), *HP full* (= resume point), *Qi full*, or *for X min/h* (the board's *pool at cap* is removed: there is no cap; and there is deliberately **no** "until the next breakthrough is affordable" condition, since affordability is never shown). A reorder handle on the right |
| **Repeat from step 1** toggle | Loop, default on. Chip: "Upkeep per loop · Free" (or the stones per loop) |
| **Reads as** (parchment) | "Fight in Thunder Peak Z2 until HP < 30%, then train at Ember Hot Springs until HP is full, then meditate at Moonlit Lake Pavilion for 1 h. Repeat." |
| Safety notes | "Routines never break through and never start a tribulation." "After a breakthrough, Battle waits until HP reaches your resume point (100%)." |
| Last loop chips | Time, +Max Qi, +Max HP, kills |
| **Pause** / **Start Routine** | Also reflected on the Auto button |

### 2.7 Sword Pavilion (Board F53; unlocks MO 5)
Opened from **Menu → Sword Pavilion**. 剑阁 seal, currencies.
| Element | Action |
|---|---|
| Baseline line | "Equipped · Iron Jian +5 · Spirit · ×1.38 Damage · deltas below compare to it" |
| **Always in stock** | Mortal swords of your current tier for Spirit Stones ([05-Equipment](05-Equipment.md)) |
| **Rotating stock (3)** | From QS 1. Spirit or Earth swords of mixed types. Each card: art, rarity, type, tier, Damage × and the **delta** vs equipped, trait, affixes, **Compare**, price as the button. Unaffordable cards say how far short and where to farm ("25.3K short · Thunder Peak Z2 ›") |
| Refresh | "New stock in 3h 42m". **Refresh now · 20 Jade** ("2/3 today") |
| Info line | "Twin Swords, Flying Swords and legendary blades can't be bought: defeat bosses and clear dungeons to find them. Stock turns every 6 h." |

### 2.8 Cultivation Grounds on the map (Board F14; no separate screen)
Meditation Sites and Training Grounds are **places on the Region map**, like dungeons. Each sits next to the combat map whose boss unlocks it ([15-Cultivation-Grounds](15-Cultivation-Grounds.md)).
| Element | Behaviour |
|---|---|
| **Ground markers** | A rounded pavilion pin: **jade + lotus** for Meditation Sites, **lavender + stone** for Training Grounds, with the effective multiplier ("×1.45"). **★** marks your best usable one. Sealed grounds carry a lock badge; too-low-realm grounds are greyed with "Requires GC 8" |
| **Filter chips** (top of the map) | **All · Battle · Meditate · Train**. A filter dims everything else and highlights the matching places with their effective rate. A chip names your current best ("Your best: Moonlit Lake Pavilion ×1.32 · Azure Lake") |
| **Ground sheet** (tap a marker) | Element medallion, kind and element, name, the unlocking boss ("Unlocked by Frost Qilin"), **Min realm** vs yours, **Upkeep** ("Free" or stones/h + "you can afford ~X h"), then **Base ×** + **element match** (sites) or **focus exercise** (grounds) = **Effective ×**, and a line comparing it with your best ("+25% over your best, Moonlit Lake Pavilion (×1.32)"). Actions: **Meditate here / Train here** (greyed while sealed) and, when sealed, **Go to <map>** |
| Shortcuts | The location ribbon on Hub and Train, and a Routine step's location chip, **open the map with the matching filter on**, centred on your best usable ground |
| Default | Switching to Meditate or Train without choosing uses your **best usable** site or ground |
| Upkeep | When stones run out, you move to your best free ground (toast + a note on the offline return) |

---

## 3. Modals, flows and toasts

### 3.1 Qi breakthrough flow (Boards F03, F04, F06, F07, F08)
| Modal | Contents | Actions |
|---|---|---|
| **Realm Breakthrough** (F03): a hanging scroll | Realm seal, "Realm Breakthrough · Nascent Soul", "Golden Core 9 → Nascent Soul 1". **Step 1 · Vessel check:** Qi vs the gate cost ("Qi 1.4M · cost 1.29M"; a full pool is not required) and the **gate pill** with quality and count. **Step 2 · Heaven's roll:** the **bagua dial** with the success % and the breakdown (base chance, gate pill quality, chance pills, Insight, body stage, accessory affix, "Watch an ad +10% → 92%"). What happens **if the roll fails** (half the Qi lost, +1 Insight, the gate pill is kept, no injury) and **if it succeeds** (the tribulation that follows, fought with your **current HP**, with the HP bar and "You may postpone it and Train to full first") | **Attempt Breakthrough** (red plaque, 突破). Helpers: watch ad (+10%), **chance-pill slots** (up to 2; "In use"; a locked pill shows its Alchemy level). Footer: "2 chance pills per attempt · the gate pill does not count" |
| **Not enough Qi** (F04) | 危险 seal, "This attempt will fail." What it costs, **current vs cost** on a bar ("Qi 150K · cost 185K"), **what you'd lose** (Qi drained to 0; Max Qi and level stay; +1 **Qi Deviation** stack with its effect and 5:00; the stacks you already carry and the combined effect) | **Refill first:** **Meditate to refill** (~time) · **Qi Recovery Pill** (count, "+50% → full"). **Try anyway** (dark, "Not recommended") |
| **Realm reached** (F06) | Realm seal (元婴), "Golden Core 9 → Nascent Soul 1 · Tribulation II cleared". Stat jumps (ATK ×, Qi rate ×, Max Qi), tribulation rewards, **New paths open** as icons (Pets, 3rd worker slot, Beast Valley, Ghost Mist Wilds), the **Memory Fragment** line (tap → journal F65), and **Consolidating…** (the new pool bar starting near empty) | **Continue** |
| **Qi Deviation** (F07): pool failure | 走火 seal, "Your Qi ran wild before it could break through." **Had vs needed** bar, the stack card (×1, effect, "Heals by itself in 5:00 · stacks are unlimited", live timer), "**Your level and Max Qi are safe.** Only the Qi you had is gone.", a "Next time" tip | **Three ways out:** **Cure now** (Meridian Mending Pill, clears all stacks) · **Meditate** (~time at the reduced rate) · **Qi Recovery Pill** |
| **The Heavens refused** (F08): roll failure | 未成 seal, "Not this time. Your foundation is unharmed." **Half the cost is lost** (−647K Qi, the pool bar after the loss), **+1 Insight** (stack count, "+10% on the next roll · spent on success"), "No injury · Nascent Pill kept". **"Gate pill kept; the chance pill was spent by the roll."** *(shown on the board, confirm)* "Next roll 77% · 87% with a new chance pill" | **Meditate to refill** · **Try again** (greyed until Qi ≥ the gate cost) · **Qi Recovery Pill** |

Levels 1–8 have no modal: the **Breakthrough** plaque on the Hub does it directly (one tap per level, so a big pool chains with repeated taps), with **Not enough Qi** (F04) as the only interruption.

### 3.2 Body stage breakthrough (Board F05)
| Contents | Actions |
|---|---|
| Stage seals (铁骨 → 银髓), "Iron Bone 9 → Silver Marrow 1". **Step 1 · HP pool check** (HP vs the stage gate cost, "HP 40K · cost 52K"; a full pool is not required). **Step 2 · Breakthrough materials**, each with owned / needed and its source (Spirit Crystal "Mining 25 · Old Sect Ruins"; Thunder Hawk Blood "Thunder Peak boss" + **Go!**; Marrow Pill "Alchemy 25"). **Step 3 · What changes** (DEF ×, Max HP before → after, the visual). "No roll. With enough HP and the materials it always succeeds." The failure rule (HP to 1, +1 Internal Injury with its effect, materials kept). "Max HP jumps to the next stage's base: a consolidation refill follows." | **Temper** (炼体 plaque; greyed with the reasons: "HP short · Blood 2/3"). Helpers: **Healing Pill** (+30%, count) · **Train** (~time) · **Go to the boss**. Footer: "Fix both red items and the plaque lights up" |

### 3.3 Heavenly Tribulation (Boards F21, F22)
| Screen | Contents | Actions |
|---|---|---|
| **Pre-fight** (F21) | 天劫 seal, the tribulation's name and number ("II · Six-Strike Lightning · GC 9 → Nascent Soul"), the strike count with the last strike's multiplier, the realm and body stage, "Breakthrough pending". **Heaven asks** table: needed vs yours (Max HP, DEF, lightning resist, with resist sources and the estimated total damage). **Current HP and Qi** (the fight uses current pools; "not full" warning). The **survival estimate** (Fair / Good with %) and what it would be at full HP. Rewards. The loss rule ("Internal Injury (5 min) only · realm stays pending · retry in 10 min / ad") | **Face the Heavens** (天劫 plaque, "with 33.1K HP · Fair") · **Postpone & refill** (a one-tap Routine: Train to full → Meditate to full) · Healing Pill helper |
| **Fight** (F22) | A short auto-sim: the storm eye, "Strike 4 of 6", the hero with HP and Qi, damage numbers with resist sources, a survival panel ("On track · strikes 5–6 est. −12.6K · ends at ~3.7K HP"), the Healing Pill auto-use line and a manual Healing Pill button. "Heaven judges you alone, pets wait below" | Healing Pill |

### 3.4 Offline return (Board F61)
A window over the dimmed Hub, with the **jade treasure chest** bursting open above it.
| Contents | Actions |
|---|---|
| 闭关 seal, "Welcome back from seclusion", "You were away 6h 12m · Routine: Grind & Grow". **How the time burned:** the incense-stick bar in three bands with time and place (Battle 2h 10m · Thunder Peak Zone 2 · "retreated ×2 at HP 30% · resumed after Train"; Train 1h 40m · Ember Hot Springs; Meditate 2h 22m · Moonlit Lake Pavilion). **Max Qi grew** and **Max HP grew** tiles. **Spoils** ("512 kills in Thunder Peak") as item slots. (The board's **Ready to break through ×1** ribbon is removed: affordability is never shown.) Life-skill output line, injuries healed, the offline-cap line ("Within the 8 h offline cap · 1h 48m unused · no upkeep paid"; any upkeep paid or switch to a free ground shows here) | **Collect** (jade) · **Collect ×2** (gold, ad tag). Footer: "Spoils go to your Bag · levels are never bought while you're away" |

### 3.5 Unlock cards (Boards F69, F70)
| Modal | Contents | Actions |
|---|---|---|
| **Unlock** (F69) | Over the dimmed Hub: an icon in a light burst, the 解锁 seal, a red banner "**New: Routines**", "UNLOCKED AT FOUNDATION ESTABLISHMENT 1", one plain line on what it does, a small picture of how it works (the Grind & Grow preset), where to find it later ("Find it later on the ⟳ tile beside Battle · Cultivate · Train"), and **Also unlocked at FE 1** chips (Loadouts ×3, Forging, Dungeon 1, Art slot 2, Woodcutting, Daily Quests) | **Go there** (jade) · **Later**. Round × closes |
| **Ground unlocked** (F70) | After a boss's first clear, over the stage map with the 击败 seal on the lair: "Unlocked!", the map, then a card for the new ground: element medallion, name, kind and element, **Meditate ×1.10**, **Min realm**, **Upkeep**, **Affinity** (+10% for a matching method). **Compared with your site** (rate now vs here, "+10%"). A method hint ("Your method, Basic Breathing, has no element. Learn a Wood method for +10% more here.") | **Use now** (opens the map with the Meditate filter on) · **Later** |

### 3.6 Toasts (Board F71A · Seal stamp, chosen 2026-10-25)
Non-blocking and short. Every toast has an **importance tier**, and the tier decides how it looks:

| Tier | What | Looks like | Time |
|---|---|---|---|
| **Progress** | Zone cleared, level up, realm and unlocks, boss awakens / defeated (first clear), quest complete, rare loot, a new pet | One **seal-stamp strip** under the top bar: a dark ink pill (h 42, gold inner rim) with a vermilion seal stamped on its left (one hanzi: 三 = zone 3, 升 = level up, 開 = unlock, 完 = quest, 勝 = boss). **One line of about 4 words** ("Zone cleared", "Golden Core 6"). A repeat merges into a "×2" badge; chained level ups merge into "Golden Core 4 → 6" | 2.5 s, one at a time (queued) |
| **Setback** | Failed breakthrough, Qi Deviation / Internal Injury, defeat, fallback, bag full, "not enough" | The same strip with the **muted seal** (破, 傷, 敗, 退, 缺) and, when something was still gained, a small reward chip (icon + number: "Breakthrough failed ◆ +1") | 2.5 s |
| **Info** | Tips, "Sorted by tier", "Fields are ripe", "Worker 2 idle" | The same strip; tips add one jade action pill ("Better site unlocked · **Switch**") | 2.5 s (tips 8 s) |
| **Resource gain** | Spirit Stones, Jade, Qi, items from quests, shop, events, chests, salvage | **No text**: the icon + "+number" ("+5", "+1.2K") flies from the hero to its counter in the top bar along a faint dotted trail; the counter glows when it lands. Qi rises into the Qi gauge. Screens without the top bar show it rising in place | 1.4 s |
| **Ambient** | Per-tap Qi, per-tick income, common battle loot, a repeat boss kill, back to battle after a rest | **No toast** (the tap float and the Battle loot feed already show them) | — |

- The long sentences the old toasts carried ("Bamboo Edge cleared · onward to Viper Hollow") go to the toast log, not on screen. Screen readers hear a meaningful label ("Zone 3 cleared", "Daily quest complete, tap to claim").
- Quest complete is tappable: the strip carries a **Claim** pill.
- Sounds: the seal landing (`ui_stamp`) for progress and setbacks, a soft `gain_arrive` when a gain reaches its counter; info strips stay quiet (the action that raised them plays its own sound).
- Reduce Motion: the strip and the gains just appear and go (no slide, stamp, flight or glow).
- **Battle** (F10, 2026-10-25) has its lane too: the strip sits under the zone rail (lower while the boss bar shows). Zone cleared, boss awakens, defeat and fallback come as strips (no more stage banners); kill gains are the Spirit Stone icon + "+N" rising in place over the fallen enemy. The fight's own callouts (art names, the boss's moves, waves) are **small seal strips in the stage** (h 30, one hanzi seal: the art's element, 凶 for the boss's moves, 一二三 for waves), above the hero or under the enemy's nameplate. Damage numbers stay as they are.
- Routes that draw no lane of their own (maps, dungeons, cosmetics, memories) get one from the overlay host, so no strip goes stale.

### 3.7 Other modals
| Modal | Contents | Actions |
|---|---|---|
| **Starter Pack offer** (F52) | See §4 | Buy · Not now |
| **Item compare** (F32) | See §2.4 | Equip · Enhance · Salvage |
| **Ascension** (M3+, not drawn) | Shown at Great Ascension peak once all requirements are met. Dao Marks preview (√(Qi × Body multiplier) × 10), the Plane left behind vs kept lists, a first look at the Immortal Plane's first realm (Loose Immortal), a hold-to-confirm with an extra "This cannot be undone" line. See [16-Planes-Ascension](16-Planes-Ascension.md) | **Ascend** · Not yet |

## 4. Shop (Boards F50, F51, F52)
Opened from the **Shop** rail icon (or Jade +). 宝阁 seal, "Shop 珍宝阁", currencies. **Tabs:** **Featured** · **Jade** · **No Ads** · **Cosmetics** · **Jade Shop** (convenience) · **Events** (the strip scrolls sideways). A **Sect Shop** tab joins when the player is in a Sect (M3).
- **Featured** (F50): the **Monthly Jade Card** as a wide ticket banner ("MOST POPULAR", 月卡, 100 / day for 30 days, total and the +10% Qi line), then a 2 × 2 grid: **Starter Pack** (ONE-TIME, "Best Value!"), **Immortal Cave** (PERMANENT), **Remove Ads**, **Daily Chest** (FREE TODAY, **Free · ad**).
- **Jade** (F51): a Remove Ads strip, then the Jade packs with a **×2 FIRST BUY** ribbon on each ("First purchase of every pack ×2").
- **Jade Shop** (convenience; board F57): extra dungeon entries, speed-ups, Bag slots, the **Name Talisman** (150 Jade, section *Other*: one rename after the free first one, §2.5 Ranks) and **Auto-Breakthrough** (300 Jade, PERMANENT: "Breaks through levels 1–8 for you when your pool already covers the cost. Never gates. Never cheaper or more likely."). Once bought, its on/off toggle lives in Settings.
- **Every tab:** the price is the button; the line "Jade buys cosmetics and convenience only. Money never buys realms or permanent power."; **Restore Purchases** at the bottom; prices in the store's local currency (the boards show USD).
- **Starter Pack offer** (F52): a modal over the Hub (礼包 seal, ONE-TIME OFFER): the contents as slots (Spirit robe, bracers, boots at your tier, 3 Qi Gathering Pills, 300 Jade), "Worth $9.99 · −90%", the price button, **Not now**. "**Shown at most once a day, never more.** Buy once, keep it through every rebirth."
- Prices, contents and the Jade ladder: [05-Monetization](../05-Monetization.md). Don't repeat them here.

## 5. Onboarding: First 30 Minutes (Milestone: M1)
**Opening (F62, F63, F64):** cutscene frames 1–2 (past life, betrayal) → frame 3 (waking as a mortal) → **Character creation** → frame 4 (title card) → tutorial. About 18 s plus creation. **Skip ▸** sits top-right of every frame (before creation it jumps to creation; after it, to the tutorial). Plays once; replay from the Memory Fragments journal. No ads, offers or account prompts before 10:00. Reduce Motion: the cracks and shards go static.
- **Frame 1 · The strongest under heaven** (0–6 s): the past self at their peak; 天下第一 brushes in. "Once, I stood above all under heaven…"
- **Frame 2 · Betrayal** (6–12 s): a faceless shadow strikes; the screen cracks in vermilion and the soul shatters into the Memory Fragments. "…until the one I trusted most struck from behind."
- **Frame 3 · Waking as a mortal** (12–18 s): a village hut, a weak young body. "This body… so weak." "But I remember everything." Tap to continue.
- **Character creation** (F63, not skippable): 启程 seal, "Your new body · Reborn as a mortal · you remember everything". **Male / Female** (the official art), **Robe dye** (7 swatches; "Realm robes change as you climb · more dyes in Cosmetics"; the chosen dye stays owned; the preview recolours the Mortal clothes live), **Name** with its brush name and a random-name button. **Begin** (启程). "Your journey begins at the Humble Hut, Meridian Opening 1."
- **Frame 4 · First breath** (18 s+, gong): the title card 修仙 "Idle Cultivation · Become the strongest again"; the new body sits at the Humble Hut and a pulsing ring invites "**Tap** to open your meridians".

| Time | Beat | Teaches |
|---|---|---|
| 0:00 | **Tutorial 1 of 6 · First breath** (F64): the Hub at MO 1 with Battle ("MO 5") and Train ("QC 1") tiles locked, Next Goal "Open your meridians". A parchment tip: "Tap your cultivator to gather Qi faster. Your dantian expands only when it is full, and only while you Meditate." A hand pointer on the hero, "+N" floating up with each tap. "The first level-up lands in seconds". **Skip tutorial** sits top-right | Meditate, tap, grow-when-full |
| 0:20 | The Cultivate tile is active at the **Humble Hut**. The Qi gauge is full and shows "Growing…" as Max Qi keeps rising (no cap). (Tutorial levels run at ×3 speed) | Grow-when-full |
| 0:40 | Meridian Opening 1 → 2. Hand pointer on **Breakthrough** once the pool covers the first cost (only the tutorial points this out). Current Qi drops by the cost; Max stays. Tip: "Breaking through spends Qi. Refill, then grow again." | Spend → refill → grow |
| 1:30 | Tip: "Max Qi never stops growing. A big pool can pay for several breakthroughs in a row, but you'll only see the cost when you try." | Chaining, hidden cost |
| 2:00 | **Mining** unlocks (the Alchemy rail icon lights up). Assign the worker to Copper Vein. Tip: "Workers keep going whatever you're doing." | Workers run in parallel |
| 3:00 | MO 5: **Battle** unlocks. Pointer on the **Battle** tile; auto-battle starts in Misty Bamboo Grove. The first sword (Mortal Iron Jian) drops (guaranteed). Tip on the fighter bars: "In battle, HP and Qi drain much faster than they slowly regenerate, and nothing grows while fighting." | Battle activity, shared pools |
| 5:00 | Equip prompt, compare card. Tip: "The Sword Pavilion sells basic swords for Spirit Stones." | Gear, swords |
| 6:00 | Combat settings tip: the **retreat point** ("the HP % where your cultivator stops fighting to avoid dying") and **Qi floor** | Retreat point |
| 6:30 | MO 9 → **Qi Condensation**: the first realm gate. A tutorial gate needs only its Qi cost, with no pill or roll. Level-up banner, the realm name changes on the name plate, and **Memory Fragment I** unlocks | Realm gates |
| 7:00 | QC 1: **Train** unlocks at the **Village Courtyard** (unlock card). Pick Stone Lifting. The HP gauge shows "Refilling…" (HP is low from fights) and the rate jumps 10×: "Training refills 10× faster than base regen. Only a full body grows stronger, and only while you Train. Tap to train faster" | Train activity, refill-first, tap |
| 8:00 | QC 5: **Alchemy** unlocks. Quest: craft Foundation Pill. The worker is shared, so prompt switching Mining → Alchemy | Resource choices |
| 10:00 | Challenge Bamboo Viper King (tuned to win). Drops Viper Fang. The player is given 2 Healing Pills afterward. **Ground unlocked** card (F70): "Bamboo Grove Hermitage · Meditate ×1.10 (Wood)". Pointer on **Use now**, then the map opens with the Meditate filter on, showing the new site's ★ and multiplier | Boss, potions, **Cultivation Grounds** |
| 11:00 | Tip: "Switch to **Cultivate** (now at the Hermitage) to fill your Qi for the breakthrough. Switch to **Train** first if your HP is low." | Choosing activities |
| 11:30 | QC 9 → **Qi Sea** (tutorial gate, Qi cost only). Tip: "The next gate needs a Foundation Pill and a success roll." | Gate preview |
| 13:00 | QS 9 → **Realm Breakthrough** scroll with the Foundation Pill. The vessel check is shown ✓ (the tutorial tops it up if needed). The first pill-gate attempt is guaranteed 100% | Pill gate breakthrough |
| 15:00 | Foundation Establishment reached: Realm reached screen. The gauge shows the big empty new pool: "Consolidating…". **Unlock card: Routines** (F69) with the Also-unlocked chips. **Go there** opens the Routine editor with the **Grind & Grow** preset (*Battle until HP < 30% → Train until HP full → Meditate 1 h*), each location pre-filled with the best unlocked one. Then Forging, Dungeon 1 and the 2nd worker (one tip at a time, queued) | Routines, consolidation, unlock rhythm |
| 16:00 | Dungeon 1 first clear (guided). The Routine pauses for the run and resumes after | Dungeons |
| 20:00 | "Close the app, your Routine keeps running" message + offline cap explained. Ask for notification permission **here**, not at launch | Offline gains |
| 30:00 | The Next Goal (main quest) takes over. Remaining tips are contextual | — |

**Rules:** at most 1 forced tap sequence at a time. Every tip is skippable, and **Skip tutorial** ends the guided part. No ads or shop offers in the first 10 minutes (per [05-Monetization](../05-Monetization.md)).

**First failure (not scripted):** the first time the player taps **Try anyway** on Not enough Qi (or HP), or HP first hits 0 in battle, a one-time tutorial override applies. The injury lasts 60 s, a card explains stacks and the cure, and a free Meridian Mending Pill is given and used.

## 6. Contextual Unlock Tips
Each system's first unlock shows an **Unlock card** (F69: banner, one line, how it works, **Go there** / **Later**, Also-unlocked chips), per the [00-Registry](00-Registry.md) schedule: Combat, Sword Pavilion, Body (Train), first Cultivation Ground (the Ground unlocked card, F70), Alchemy, Routines, Forging, Woodcutting, Dungeon, Daily Quests, Rebirth ("Not yet. Rebirth when progress slows"), Tribulation, Trial Tower, Fishing, Cooking, Achievements, Pets, Spirit Fields, Sect, Reforge tier 2, the 2nd method slot. Unlocks that land together share one card (the main one on the banner, the rest as chips).

Later tips use the **tip strip** (F71A info tier: one line of about 4 words + one action pill):
- "Body lags · train first" (**Train**)
- "Bag nearly full" (**Bag**)
- "Try an easier zone" (**Map**)
- "You haven't Meditated today. Qi only grows while Meditating." (not built yet; keep it to about 4 words when it is)
- "Better site unlocked" / "Better ground unlocked" (**Switch**, when the current one isn't your best)
- "Refill HP first" (**Train**, a tribulation is pending)
- First Talisman, Ring, or Pendant drop: "Check your new accessory" (**Gear**)

## 7. Notifications (local push unless noted)
| Notification | Trigger | Default |
|---|---|---|
| Offline gains capped | 8 h (or 12 h) after leaving | On |
| Spirit Field ready | All plots harvestable | On |
| Dungeon entries refreshed | Daily reset, if entries were used yesterday | On |
| ~~Breakthrough ready~~ | **Removed** (Vessel Model v2, 2026-10-21): it would reveal whether the pool covers the cost | — |
| ~~Body stage ready~~ | **Removed** for the same reason | — |
| Injuries healed | All injury stacks ended while offline (only if 3+ stacks) | Off |
| Routine stopped | Upkeep couldn't be paid and the Routine moved to a free ground, or a Routine step can't run | On |
| Pill/meal buff expired | Long buff ends | Off |
| Event started | Remote push | On |
| Sect Boss spawned | Remote push | On (Sect members) |

Rules: max **2 notifications per day**, quiet hours 22:00–08:00, every type can be toggled in Settings → Notifications (§8).

*Built in M1 (2026-11-23, `game/lib/app/services/notifications.dart`):* Offline gains capped, Routine stopped (found by projecting the offline run when the app is left) and Dungeon entries refreshed, each with its Settings toggle; planned when the app goes to the background and cancelled on return. The Android 13+ permission is asked by the minute-20 tip ("Your Routine runs while away · Alert me") or when a toggle is switched on, never at launch.

## 8. Settings (Board F67)
Opened from **Menu → Settings**. 设置 seal. Four framed sections:
| Section | Rows |
|---|---|
| **Sound** | Music, Effects, Ambience (sliders) |
| **Notifications** ("max 2 a day") | One toggle per type (the board shows Offline gains capped (8 h), Breakthrough ready, Routine stopped, Body stage ready; the two "ready" toggles are removed under Vessel Model v2; the list holds every type in §7), **Quiet hours** ("22:00 – 08:00 ›") |
| **Display & comfort** | Language ›, Number format › ("1.2M · suffix"; also scientific 1.2e6 and engineering), **Text size** (S / Normal / L / XL), Colour-blind aid › (Off or one of 3 palettes), Reduce motion, Low-power mode · 30 fps, Dim screen while idle, Damage numbers (toggles) |
| **Account** | Cloud save (status, e.g. "Linked · Google Play · 2 min ago", **Unlink**), Export save code ›, Restore purchases (**Check**), Privacy policy · Terms · Credits, version, **Delete account** ("30-day grace, then gone") |

- **Combat defaults** (retreat point, resume point, Qi floor, Healing Pill auto-use) live in **Combat settings** (F11), which apply to every map.
- **Help and Support** live in the Menu (§1.4).
- Not on the board yet, kept from the old spec until placed: haptics on/off, confirmation styles (rebirth confirm, salvage rarity confirm; the "not enough Qi/HP" warning can't be fully disabled for realm/stage gates), and "always use the best unlocked site/ground" (default on) vs "remember my choice". **Hold to auto-tap** (default off; see §9) also goes here, and so does the **Auto-Breakthrough** toggle once it's bought in the Jade Shop (§4).

## 9. Accessibility
| Area | Support |
|---|---|
| Numbers | Formats above, thousands separators by locale |
| Text size | S / Normal / L / XL, layouts tested at XL |
| Colour-blind | Rarity shown by colour **and** border shape/icon; element icons have unique shapes; Colour-blind aid with 3 palettes |
| One-handed | All primary actions (including the activity tiles) in the bottom 60% of the screen |
| Tapping | **Hold to auto-tap** (setting, default off): an accessibility alternative for players who can't tap fast. While the setting is on, holding the hero taps automatically at **5 taps/s** (half the manual maximum) |
| Motion | Reduce motion (no screen shake, no flashing on tribulation lightning; cutscene cracks go static; storyboards cross-fade) |
| Screen readers | Labels on all buttons and resource values (iOS VoiceOver, Android TalkBack); every icon-only control on the boards carries one |
| Touch | Targets ≥ 44 px; text contrast ≥ 4.5:1 (outlined text on art, cream text on a dark panel) |
| Haptics | On/off |

## Decisions
- **Source of truth:** the final-look boards F01–F71 (decided 2026-10-21). Docs follow the boards.
- **Navigation:** no bottom tabs and no "More" tab. Hub side rails + the Menu panel; secondary screens use back; activity tiles only on Hub, Train and Battle.
- **Train** is its own activity screen (F02), not a sub-tab.
- **Character customization:** male or female + robe dye colours (decided 2026-10-19).
- **Realm robes and dyes (decided 2026-10-22):** one robe per realm, worn on every screen that shows the hero (Hub meditate, Train training pose, Battle, Gear and Cosmetics stand, realm-up, tribulation, Trial Tower, Rebirth, portraits and map pins):

  | Realm | Robe | Art |
  |---|---|---|
  | Meridian Opening | Mortal clothes (beige hemp tunic, faded blue trousers) | `*_mortal_*` |
  | Qi Condensation | Outer-disciple robe (medium-blue cotton, white edges, brown belt) | `*_qc_*` (to make) |
  | Qi Sea | Inner-disciple robe (azure silk over white, white cloud trims, silver) | `*_qs_*` (to make) |
  | Foundation Establishment | The blue-white fur robe (official set) | `*_stand`, `*_meditate`, `*_battle`, `*_train` |
  | Golden Core (and later realms until their robes exist) | Golden Core robe (white, royal blue and gold, fur, core orb) | `*_golden_core` + `*_gc_*` (to make) |

  Until a robe has art for a pose, the nearest lower robe that has it is drawn (else the nearest higher). A worn **robe set** overrides the realm robe once its art exists; the F35 "Show realm robe" toggle goes back. A **dye** recolours the robe's blue in code on whichever robe is worn (no per-dye art): `game/lib/app/ui/kit/hero_image.dart` + the masks from `game/tool/dye_mask.py`; dyes don't apply while a robe set is worn.
- **Tutorial ×3 Qi speed-up:** invisible.
- **Tablet landscape:** not at launch.
- **First failure:** taught at the first natural "not enough" moment, not scripted at 4:00.
- **HP/Qi display:** the Qi gauge on the Hub (no HP pillar), the HP gauge on Train, fighter bars on Battle, a pools panel on screens that use them. No mini bars on other screens.
- **Vessel Model v2 (2026-10-21):** no cap; costs paid from current; chaining; tap the hero (1 s of the rate per tap, max 10/s; was 0.5 s) replaces Focus / Push; *Hold to auto-tap* (5/s) for accessibility; no affordability indicator anywhere (cost shown only after tapping the plaque).
- **Retreat / resume defaults:** 30% / 100%. **Healing Pill auto-use default:** below 40% HP.
- **Loadouts:** 3 one-tap tabs on Equipment.
- **Rebirth confirm:** hold 2 s.
- **Starter Pack offer:** shown at most once a day.
- **Daily Merit:** jade chest at 3/5 (a normal reward: Spirit Stones equal to one daily quest, plus 1 Qi Gathering Pill), gold chest at 5/5 (+20 Jade, +1 Weekly point).
- **Healing Pill auto-use** is **one setting** (Combat settings F11, default 40%) used everywhere: maps, dungeons, the Trial Tower and tribulations.
- **Achievement bonuses** apply only once claimed (tap ✓ on F55).
- **Tabs are text only** (no icons), to keep them roomy and stop overflow (2026-10-21). Badges stay.
- **Achievement rings:** bronze ≤3%, silver 4–9%, gold 10–19%, jade ≥20%.
- **Chance pills:** a failed roll spends them; the gate pill is kept (decided 2026-10-21).
