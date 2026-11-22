# Screens v3 · art that would make the set stronger

Set 3 (`tools/store/promo.html`) is built only from existing art. These images would replace the stand-ins it uses now.
Generate them in ChatGPT (GPT Image, the official style) and save them to `art/_inbox/` under the ids below. After you
approve them, swap the file in the frame noted for each.

The rules from `CLAUDE.md` apply. A NEW human gets the hero stand (`f_stand`) plus the Ember Wolf (`B2`) as style references.
An EDIT row gets only its base. Ask for a real transparent background. Keep every detail on the body, with nothing
floating around it.

## 1 · `promo_betrayer` · The Betrayer (NEW human, frame 2)
Stand-in now: the Tide Priest (`m11_tidepriest`) blacked out to a silhouette, with red eyes drawn in code.
Attach: `f_stand` + `B2` as style references.

> The attached images are style references only: match their art style, line weight and shading, but do not copy their designs or include them in the picture. A tall, elegant, treacherous cultivator in layered dark plum and black robes with a high collar, long black hair partly hiding the face, a thin cruel smile, faintly glowing red eyes, one hand raised holding a slim straight jian sword with a dark crimson blade, the other hand hidden in a wide sleeve, a broken jade pendant at the belt. Pose: looming and menacing, stepping forward to strike from behind, body turned 3/4 view facing left. chibi murim xianxia RPG game art, cute but menacing, big expressive eyes, rich saturated palette, glossy highlights, bold dark outer outline, slightly simplified shading so it reads at small size, light from top-left, full body, no floating rocks, shards, debris, particles, sparks, lightning or magic effects around it, nothing detached from the body, mobile game asset, real transparent background (no checkerboard pattern), no text, no watermark

In code the figure is still blacked out with a red rim. A full-colour version also works there.

## 2 · `hero_f_fish` / `hero_m_fish` · Lin Yue / Lin Feng fishing (EDIT, frame 7)
Stand-in now: `f_mortal_meditate` sitting with the `rod_spirit_crystal` icon laid over her lap.
Attach: only the base (`f_mortal_stand` for the female, `m_mortal_stand` for the male).

> The exact same character, sitting on the edge of a short wooden pier with legs dangling, holding a long bamboo fishing rod in both hands, the rod angled up and forward to the right, a thin fishing line hanging from its tip and ending in a small red-and-white float, a small woven fish basket beside the hip, a relaxed happy smile. Same face, hair, eye colour, proportions, plain mortal robe and art style as the attached image. Full body including the pier plank, 3/4 view facing right, chibi murim xianxia RPG game art, bold dark outer outline, glossy highlights, light from top-left, no water, no splashes, no fish in the air, nothing floating around the character, no effects, real transparent background (no checkerboard pattern), no text, no watermark

## 3 · `hero_f_alchemy` · Lin Yue brewing (EDIT, frame 7, optional)
Stand-in now: the cauldron icon (`hub/alchemy.svg`) with no one tending it.
Attach: only `f_stand`.

> The exact same character, kneeling on one knee beside a small bronze three-legged alchemy cauldron, one hand fanning the fire under it with a round paper fan, the other hand holding up a single round golden pill between two fingers, a proud focused expression, sleeves tied back. Same face, hair, eye colour, proportions, robe and art style as the attached image. Full body with the cauldron, 3/4 view facing right, chibi murim xianxia RPG game art, bold dark outer outline, glossy highlights, light from top-left, no smoke, no steam, no flames rising above the cauldron, nothing floating around the character, no effects, real transparent background (no checkerboard pattern), no text, no watermark

## 4 · Pet evolutions (already in the manifest, frame 6)
Stand-in now: the evolved form in the EVOLVE showcase is the Ember Wolf (`B2`), labelled "Blazing Fox Lord".
Generate the existing rows `p01_s2` (Twin-Tail Fox) and `p01_s3` (Nine-Tailed Fox) in `art/character_manifest.csv`.
They come up in `py tools/inbox.py next` as usual. When `p01_s3` is approved, change frame 6 to show
`p01_s1 → p01_s3` and rename the plate to "Nine-Tailed Fox".

## Not a ChatGPT job: a sect hall background (frame 8)
Frame 8 stages the world-boss raid on the Star Sea Ruins battle stage (`map16`). A sect courtyard or hall interior
(banners, a big gate, a training plaza) would be an ink-wash SVG background, made in the Opus backgrounds pipeline
(`art/bg/MAPS-BRIEF.md`), not in ChatGPT.
