# Combat-art signature VFX: brief

The 19 combat arts of v1.0 (M1 + M2, [content/06-Techniques](../../content/06-Techniques.md)) each get a **signature effect**: 1–3 hand-written SVG sprites plus a **recipe** (a JSON timeline) that tells the game how to animate them. The arts already have **icons** (`art/ui/items/techniques/art_*.svg`); keep each effect recognisably the same idea as its icon (same colours, same key shape), but this is the thing that happens *on the battlefield*.

Read first: [08-Art-Bible §9 VFX Language](../../08-Art-Bible.md) and §4.4 Elements, and [art/ui/UI-STYLE-SPEC.md](../ui/UI-STYLE-SPEC.md) (hard rules 1–3, the palette and "Effect sprites"). Where this brief and the spec differ for effects, **this brief wins**.

## How the game uses them
- The battle stage is **390 × 560** (phone points). Ground line **y = 406**. The hero stands in the left third (box x 26–144, y 236–406, sword hand ≈ (128, 300), centre ≈ (85, 320)); the enemy is centred on **x = 302**, standing on y = 406, between 90 px (swarm) and 190 px (boss) tall.
- Sprites are moved, scaled, rotated, faded and tinted **in code** (Flame). Your SVG is one still image per part; motion comes from the recipe. Cores and glows are drawn with **additive blending** in game, so keep cores near white.
- Arts fire every 4–20 s, in idle play for hours: they must read instantly, then get out of the way. **Total effect time 0.5–1.2 s** for attacks, up to the buff duration for auras (looping gently).
- An art is a step up from a normal hit and below a tribulation: bigger than a crit, never full-screen. Screen shake 2 px (single target) or 4 px (all enemies, big hitters). Respect a 60-particle budget.

## Detail level (user direction, 2026-10-19)
**Illustrated, as richly detailed as our GPT characters** (see `art/masters/hero_official/` and `art/monsters/`): glossy, layered, hand-painted. Not simple shapes, not flat clip-art. Every effect has several painted layers (soft outer glow, a body with inner gradients and folds, crisp bright inner strokes, glints and small secondary sparks). Solid objects carry real ornament: an engraved jian with a guard and tassel, feathered flame crows with eyes and wing tips, scaled wave crests with foam curls, faceted ice with internal refraction lines, rocks with planes and cracks, veined leaves, a bell with cast rims and a cloud pattern. Detail must still read at display size (no strokes thinner than ~1 px on screen), so put it in shape, colour and highlights rather than hairlines.

## Sprite rules
1. **Self-contained SVG**, ids prefixed with the file name, no `<text>`, no `<image>`, no CSS, no animation (UI-STYLE-SPEC rule 1–3). Light filters (`feGaussianBlur`) are allowed for glows; prefer radial gradients.
2. **No rosewood outlines** on effects. Energy is shaped by its colour ramp: **white-hot core → element colour → darker element edge → transparent**. Never one flat colour.
3. A **solid object inside an effect** (the flying sword, a crow, an ice needle, a vine, a stone wall) may have a thin *dark element-coloured* edge (not rosewood) so it reads on light maps, plus one highlight from the top-left.
4. **Shape language per element** (Art Bible §9): Metal = straight slashes, triangle shards, sword glints · Wood = curving leaves, vines, spirals · Water = arcs, droplets, ripples · Fire = upward teardrops, embers, licking tongues · Earth = chunky hexagon/square rubble, dust, stone slabs.
5. **Element colours:** Metal `#D8DDE6` (with cool white and steel `#8C96AC`; Lightning Spear adds violet-blue `#8C7BFF` like `kit/vfx/fx_lightning.svg`) · Wood `#5DBB63` (poison: sickly violet-green `#9A6AE8`/`#7CC44A`) · Water `#3FA7D6` (ice: `#C8F4FF`) · Fire `#F2643B` (core `#FFF2A0`, mid `#FFA020`; Demon Flame: crimson-black `#B0102A` with a violet core) · Earth `#C9954C` (stone `#A69EB8`; Void Collapse: starry indigo `#2C2A6B` with violet `#8C6BE0`).
6. **Must read on both a light and a dark battlefield.** Check on `stage_map01.png` (pale bamboo day) and `stage_map03.png` (moonlit night). On light maps, white cores vanish: give every effect a saturated/darker element rim so its shape survives.
7. Leave the hero and the enemy readable: effects frame or cross them, they never paint a solid blob over a face for more than ~100 ms.

## Parts, canvases and display sizes
Use only the parts an art needs. File names: `vfx_<art_id>_<part>.svg` (art_id = the icon's name without `art_`, e.g. `flying_sword`).

| Part | What it is | viewBox (draw at 2× display) | Shown on stage at about |
|---|---|---|---|
| `proj` | Travels hero → enemy. **Points right** (+x), head at the right edge, tail fading left | `0 0 200 100` (width 400 height 200) | 100 × 50 |
| `impact` | Burst on the target | `0 0 240 240` (480 × 480) | 120 × 120 |
| `strike` | A close blow shape on the enemy (palm print, fist shockwave, slash fan) | `0 0 240 240` | 120 × 120 |
| `field` | Covers the enemy side for an all-enemies art (wave, storm, mist, eruption) | `0 0 520 300` (1040 × 600) | 260 × 150, centred x ≈ 290, bottom on the ground |
| `ground` | Sits on the ground line (roots, cracks, wall base) | `0 0 320 160` (640 × 320) | 160 × 80, bottom edge on y = 406 |
| `aura` | Around the hero for buffs/shields/heals (loops while active) | `0 0 300 380` (600 × 760) | 150 × 190, centred on the hero |
| `cast` | Small flash at the hero's hand/body as the art starts | `0 0 160 160` (320 × 320) | 80 × 80 |

Reuse the shared kit particles in recipes rather than drawing new ones when they fit: `art/ui/kit/vfx/` → `fx_beam, fx_blade, fx_droplet, fx_ember, fx_glow, fx_ink, fx_leaf, fx_lightning, fx_petal, fx_ring, fx_shard, fx_slash, fx_smoke, fx_spark, fx_swirl` (generic white ones are tinted in code).

## Recipe (one JSON per art)
`art/vfx/recipes/<art_id>.json`, exactly this shape (times in ms from the cast):
```json
{
  "art": "flying_sword", "name": "Flying Sword", "element": "Metal", "target": "single",
  "parts": {
    "proj":   { "file": "vfx_flying_sword_proj.svg",   "display": [100, 50],  "anchor": [0.85, 0.5] },
    "impact": { "file": "vfx_flying_sword_impact.svg", "display": [120, 120], "anchor": [0.5, 0.5] }
  },
  "timeline": [
    { "t": 0,   "dur": 140, "part": "kit:fx_glow", "at": "hero.hand", "tint": "#D8DDE6", "scale": [0.4, 1.0], "opacity": [0, 1], "ease": "easeOut" },
    { "t": 120, "dur": 220, "part": "proj", "from": "hero.hand", "to": "enemy.center", "ease": "easeIn", "trail": { "count": 3, "gapMs": 35 } },
    { "t": 340, "dur": 280, "part": "impact", "at": "enemy.center", "scale": [0.6, 1.15], "opacity": [1, 0], "ease": "easeOut" }
  ],
  "hitAt": 340, "hitStopMs": 50, "shakePx": 2,
  "particles": [ { "kit": "fx_shard", "count": 6, "tint": "#D8DDE6", "at": "enemy.center", "spread": 40, "dur": 320 } ],
  "heroPose": "cast", "sfx": ["cast_metal"],
  "notes": "one short line for the programmer"
}
```
- `at` / `from` / `to` anchors: `hero.hand`, `hero.center`, `hero.feet`, `enemy.center`, `enemy.feet`, `enemy.top`, `enemySide.center` (≈ 290, 330), `stage.center`.
- Follow the **three phases**: anticipation ≈ 20% (gather at the hero), impact ≈ 10% (the hit: flash, hit-stop, shake), dissipation ≈ 70% (particles, fade).
- `target`: `single`, `all` (all enemies), or `self` (buff/heal/shield). Buff/shield arts add `"loop": { "part": "aura", "durationMs": <buff length> }`.
- `sfx`: the matching `cast_<element>` id from [11-Audio](../../11-Audio.md) §4, plus any hit sound there that fits.

## The 19 arts (direction)
| Art (id) | Elem | What happens | Parts |
|---|---|---|---|
| Flying Sword (`flying_sword`) | Metal | A spirit jian leaves the hero's hand, flies point-first with a white speed trail, pierces with a sharp star-glint and a fan of steel shards | proj, impact |
| Golden Bell Guard (`golden_bell_guard`) | Metal | A translucent golden temple bell drops over the hero (rings once), then stays as a faint bell-shaped shimmer for 6 s | cast, aura |
| Lightning Spear (`lightning_spear`) | Metal | A jagged violet-white lightning javelin thrown flat; impact = crackling starburst; on Stun, a small spark ring orbits the enemy's head | proj, impact |
| Thousand Blades (`thousand_blades`) | Metal | Three waves of many small flying swords rain diagonally across the whole enemy side | field, impact |
| Vine Bind (`vine_bind`) | Wood | Vines burst from the ground under the enemy and coil up its legs; on Root they stay wrapped with a leaf or two | ground, impact |
| Verdant Heal (`verdant_heal`) | Wood | A spiral of leaves and green light rises around the hero; a soft jade bloom at the chest | aura, cast |
| Poison Mist (`poison_mist`) | Wood | A low violet-green toxic cloud rolls over the enemy side and lingers 6 s with bubbles | field |
| Thorn Storm (`thorn_storm`) | Wood | A whirling storm of thorns and leaves sweeps the enemy side twice; impact nicks (Bleed) | field, impact |
| Mountain Fist (`mountain_fist`) | Earth | A giant translucent stone fist punches the enemy; ochre shockwave ring and chunky rubble | strike, impact |
| Water Mirror Shield (`water_mirror_shield`) | Water | A round rippling water mirror forms in front of the hero, ringed with droplets; shimmers while it lasts, shatters into droplets when broken | aura, impact |
| Frost Needle (`frost_needle`) | Water | A fan of three slim ice needles; impact = frost flower burst; on Freeze, ice crystals crust the enemy's feet | proj, impact, ground |
| Tidal Wave (`tidal_wave`) | Water | A curling blue wave with a white crest crashes left→right across the enemy side, pushing back | field |
| Star Sea Torrent (`star_sea_torrent`) | Water | Six streaks of deep-blue water full of tiny stars rain on the target; each hit a small star splash | proj, impact |
| Earth Wall (`earth_wall`) | Earth | Hexagonal stone slabs burst up in front of the hero into a short wall; dust; it stays as a shield, crumbles at the end | ground, aura |
| Void Collapse (`void_collapse`) | Earth / Void | Space cracks open over the enemy side: an indigo rift with stars, sucks inward, then implodes with a violet flash | field, impact |
| Flame Palm (`flame_palm`) | Fire | A burning palm print slams the enemy, licking flames curl off it (Burn) | strike, impact |
| Fire Crow Strike (`fire_crow_strike`) | Fire | Three blazing crows (simple stylised birds of flame) dive one after another, each bursting in embers | proj, impact |
| Lava Eruption (`lava_eruption`) | Fire | The ground on the enemy side splits, lava geysers erupt, molten droplets fall, cracks glow then cool | ground, field |
| Demon Flame (`demon_flame`) | Fire | The hero's sword hand ignites crimson-black (it costs HP: a red flicker on the hero), then a single huge dark-crimson flame lance with a violet core hits one enemy | cast, proj, impact |

## Batches (one agent each)
1. **Metal:** flying_sword, golden_bell_guard, lightning_spear, thousand_blades
2. **Wood + fist:** vine_bind, verdant_heal, poison_mist, thorn_storm, mountain_fist
3. **Water + wall:** water_mirror_shield, frost_needle, tidal_wave, star_sea_torrent, earth_wall
4. **Fire + void:** flame_palm, fire_crow_strike, lava_eruption, demon_flame, void_collapse

## Self-check (required before you finish)
- Copy the stage template and reference images from the folder named in your task into your own temp folder. For **each art**, make 3 frames (anticipation / impact / dissipation) on **both** stages, with the sprites at their display sizes and anchors, and screenshot them with headless Chrome:
  `"C:\Program Files\Google\Chrome\Application\chrome.exe" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files --force-device-scale-factor=1 --screenshot=OUT.png --window-size=W,H "file:///PAGE.html"`
- Look at every screenshot. Fix anything that disappears on the light map, swallows the fighters, reads as the wrong element, or looks flat. Then delete your temp folder.
- Deliver: the SVGs in `art/vfx/arts/`, the recipes in `art/vfx/recipes/`, and in your final message one line per art with what you made and anything you are unsure about.
