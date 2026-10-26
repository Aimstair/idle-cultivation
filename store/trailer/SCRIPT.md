# Idle Cultivation · trailer script (draft 1, 2026-10-27)

**Hero cut: 30 s.** It comes in two framings:
- 16:9 for the Google Play promo video and YouTube;
- 9:16 for TikTok, Reels, Shorts and ads.

There is also a **15 s cutdown**, and two end cards: **Pre-register** (before launch) and **Play free** (at launch).

**Voice:** none. On-screen text carries the story, in the opening cutscene's own lines (F62), so the ad works with the sound off. That matters because most ads autoplay muted.

**Audio:** our synthesised score, plus the game's own sound effects:
- the guqin intro;
- war drums (`stg_boss_intro`) for the boss;
- a gong on the title.

**Everything shown is in v1.0:** realms Meridian Opening → Golden Core 9, combat arts, 8 bosses, the forge, body tempering, offline gains. Pets are not shown.

| Time | Picture | On-screen text | Sound |
|---|---|---|---|
| **0:00–0:03 · Hook** | Gold robes, a blazing aura, a sword of light, rivals fallen below. 天下第一 brushes in. | "Once, I stood above all under heaven…" | One deep guqin note, a low choir swell |
| 0:03–0:05 | A faceless shadow with red eyes strikes from behind. The screen cracks in vermilion and the soul shatters into white shards. | "…until the one I trusted most struck from behind." | Glass crack, then silence |
| 0:05–0:07 | A village hut at morning. Lin Yue wakes in a weak mortal body, then looks up with a confident smirk. | "This body… so weak." / **"But I remember everything."** | A soft breath, then the first beat of the drums |
| **0:07–0:10 · Cultivate** | She sits cross-legged and qi rings pulse. Tap numbers climb fast: +3 → +31 → +128 → +1.2K. | **CULTIVATE** | Rising guqin arpeggio, gain chimes |
| 0:10–0:13 · Breakthrough | Tribulation lightning. The realm seals stamp in sequence: 开脉 → 凝气 → 气海 → 筑基 → **金丹**. Her robe changes from mortal cloth to the Golden Core robe. | **BREAK THROUGH** | A thunder crack on each seal, building |
| **0:13–0:17 · Battle** | Fast cuts: Flying Sword volleys, Vine Bind, monsters fall, damage numbers, loot flying to the counters. | **MASTER COMBAT ARTS** | Drums full in, hit sounds, art whooshes |
| **0:17–0:22 · Boss** | The battle dims and an ink band rolls across. The Thunder Hawk's silhouette rises, then bursts into colour. The 首領 seal stamps. Lin Yue and the hawk clash in a white flash. | **DEFEAT LEGENDARY BOSSES** | `stg_boss_intro` drums → gong → impact |
| 0:22–0:25 · Grow | Quick beats: a forge hammer sparks and a gold-rarity item glints. Body tempering at the hot springs. Then the moon arcs to the sun over her meditating, and gains pour in. | **GROW STRONGER — EVEN WHILE YOU SLEEP** | Hammer clink, a soft gold shimmer, the music opens out |
| **0:25–0:30 · End card** | Icon B and the title 修仙 **Idle Cultivation** stamp in with a gold ring. Tagline. Google Play badge. | **BECOME THE STRONGEST AGAIN** · *Pre-register now* (or *Play free now*) | Gong, the final guqin chord rings out |

## 15 s cutdown
1. 0–3 s: the hook (past life + betrayal compressed).
2. 3–5 s: "But I remember everything."
3. 5–8 s: Breakthrough seals.
4. 8–12 s: Boss entrance and clash.
5. 12–15 s: End card.

## 9:16 notes
- Same beats, with the characters stacked vertically.
- Text sits in the top third, clear of the TikTok/Reels UI at the bottom and right.
- The end card's CTA sits above the bottom 20%.

## How it would be made (after storyboard sign-off)
- **Frames:** animated HTML scenes from the store-art pipeline (`tools/store/`) and the game's own art, VFX and the boss-entrance/ink-wipe animations, rendered frame by frame with puppeteer.
- **Music:** cut from our synthesised score.
- **Encoding to MP4 needs ffmpeg,** which isn't installed on this PC. Installing it is a new tool, so I'll ask first.
