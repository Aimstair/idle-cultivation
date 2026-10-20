# v1.0 screens · final look — brief for the screen designers

The user wants **every screen of the v1.0 launch build (M1 + M2) drawn in the final look**, put on the design canvas for review **before** the app is built from them. Two boards already set the look and are the quality bar:

- `design/screens/F01_Hub.dc.html`: ★ Hub · visual target (the final look). **Study it first.**
- `design/screens/F10_Battle.dc.html`: ★ Battle · live sim (the Battle screen, decided).

Everything you draw must look like it ships in the same game as those two: same materials, same outlined text, same painted art, same density. They are a premium mobile gacha-RPG menu set in Chinese martial-sect materials (rosewood, gold, red lacquer, jade, parchment), not a web app.

## 1. Deliverable and format

One file per screen: `design/screens/<ID>_<Name>.dc.html` (IDs are assigned below). Each is a canvas artboard, **390 × 844** (phone, portrait) unless the list says otherwise (storyboards are 1704 × 980).

Skeleton (keep every line of it; `./support.js` exactly so):

```html
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Quests</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Baloo+2:wght@600;700;800&amp;family=Nunito:wght@700;800&amp;family=Ma+Shan+Zheng&amp;display=swap">
<style>
/* paste design/screens/_base.css here VERBATIM, then your board's own rules below it */
</style>
</helmet>
<div class="ic" style="width:390px;height:844px;position:relative;overflow:hidden;background:#1E1A2A">
  ... the screen ...
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":390,"height":844}}'>
class Component extends DCLogic {
  renderVals() { return {}; }
}
</script>
</body>
</html>
```

Rules that bite:
- **Static markup only.** No `{{holes}}`, `<sc-for>`, `<sc-if>`, no script-built UI. Write every row out by hand (it is a mockup of one moment). CSS keyframe motion is welcome (see §3.7).
- **Assets are referenced as `@/<repo path>`**, e.g. `<img src="@/art/ui/kit/controls/btn_back.svg">` or in a helmet rule `url("@/art/...")` (always quoted). I swap these for canvas uploads when publishing. Never use `data:` URIs, absolute `file://` paths or `/_blob/` ids. `url()` only inside `<helmet><style>`, never in an inline `style="…"` (that is why the 9-slice frames are classes).
- Close every element, quote every attribute, no `<iframe>`, no emoji (inline stroke SVG or kit art instead), no web fonts other than the three in the skeleton.
- Accessible as drawn: real `<button>`/`<a>` for controls (an `<a class="btn">` is fine), `aria-label` on icon-only buttons, decorative SVG `aria-hidden="true"`. Touch targets ≥ 44 px. Text contrast ≥ 4.5:1 (outlined `.st` text on art passes; plain cream text needs a dark panel behind it).
- No fake phone status bar. The screen starts at the top edge (the app adds the safe area).

**Preview your boards** at real size with the real art (the script maps `@/` to local files and screenshots with headless Chrome):

```
py "C:/Users/Eric/AppData/Local/Temp/claude/C--Users-Eric-Documents-Passion-Projects-idle-cultivation/fb60a4bf-79ad-45a4-a81a-eed2e865d204/scratchpad/boards/preview.py" design/screens/F20_Quests.dc.html
```

It writes `F20_Quests.png` (and a `.preview.html`) next to the board and lists missing assets. **Look at every PNG** (Read it), compare it with `F01_Hub.png`, and fix overflow, clipped text, crowding, weak hierarchy and anything that looks web-like, then re-render. Keep the `.png` and `.preview.html` files: I review from them.

On this PC run Python as `py`. Don't install anything.

## 2. The sample save (keep every screen consistent with it)

Unless a screen needs a different moment, show this player:
- **Lin Yue** (林月), male hero (official GPT art), **Golden Core 4** (GC 4 · 金丹), body **Iron Bone 6** (铁骨).
- **48.2K** Spirit Stones, **320** Jade. Sword: Spirit-rarity Iron Jian ×1.38 or a Thunder-tier saber.
- Meditating at **Moonlit Lake Pavilion** (×1.32, Water); training at **Ember Hot Springs**; fighting in **Thunder Peak** (map 6, Metal, GC 2–6) **Zone 2**, boss **Thunder Hawk**. Region 3 **Thunder Spine Mountains**.
- Next realm gate: GC 9 → **Nascent Soul** needs the **Nascent Pill** and **Tribulation II · Six-Strike Lightning**.
- Systems that unlock later than GC (Pets at NS 1, combat art slot 3 at SF 1…) are shown from a later save with plausible later-game numbers (for example NS 3 for Pets).

All names, tiers, unlock levels and numbers come from the docs, never invented: `content/00-Registry.md` (single source of truth), `content/14-UI-Tutorial.md` (screen-by-screen spec, §2–§9), `01-GDD.md`, `content/03-Combat-Maps.md`, `content/15-Cultivation-Grounds.md`, the other `content/*.md` files and `03-Economy.md`. If a fact you need isn't in the docs, use a clearly plausible value and list it in your final report as an assumption. No lorem ipsum.

## 3. The look

### 3.1 Palette (from `art/ui/UI-STYLE-SPEC.md`)
Rosewood `#5A2A16 → #3A190C → #1A0804` (frames, panels), outline `#2A1008`, gold `#FFF6C8 → #FFD45A → #D69A2A` with edge `#FFE7A0` and rim `#E8B657` (rims, hero actions, currency only: don't make everything gold), red lacquer `#FF6A44 → #C21E10 → #5A0A04` (the big action, alerts, seals), jade `#C8FFE6 → #3FC79A → #0E6A50` (confirm, active, Qi growth), Qi cyan `#C8FBFF / #5FD3E0 / #1A8E98`, HP red `#FF9A86 / #F0503A / #A81A0E`, Tempering violet `#E6DCFF / #8C7BD9 / #5A48B0`, rebirth/karma purple `#EAD8FF → #9A6AE8 → #3A1E7A`, parchment `#FFF8E4 → #E9CF98` with ink `#3A1A0C` / `#7A5A44`, cream text `#FFF3D6`, muted `#E9D9C0`, dim `#9A8A7A`. Rarity: Mortal grey, Spirit blue, Earth green… use the kit's `rarity_*.svg` frames, never re-draw them.

### 3.2 Type
- **Baloo 2 800** with the outline (`.st`) for titles, labels on art, numbers, buttons. Sizes: screen title 20–22, section 15–16, labels 12–13, chips 10–11.
- **Nunito 700/800** for body copy and descriptions (12–13 px), cream on rosewood or ink on parchment.
- **Ma Shan Zheng** brush hanzi for seals, the 突破-style action glyphs, location glyphs and big ceremonial moments. Hanzi are decoration plus meaning; the English always says it too.

### 3.3 Screen chrome (every screen except Hub, Train and Battle)
- **Background**: a painted place, never a flat colour. Use a Cultivation Ground (`art/bg/grounds/*.svg`), a battle layer set (`art/bg/battle/mapNN_far|mid|near.svg`) or a map (`art/bg/maps/...`) that fits the screen (Alchemy → a furnace-ish ground like Volcano Crater Forge, Quests → the sect courtyard, Shop → a treasure-ish ground…), full-bleed, then a dimming layer `rgba(30,16,22,.55–.7)` and a darker band behind the header. The world stays visible at the edges.
- **Header** (top 0–64): `btn_back.svg` 44 × 44 at left 8, top 10 (it's a `<button aria-label="Back">`), then the screen's **seal** (`.seal`, 40–44 px, two hanzi) and the title in `.st` 20–22 px. Currencies on the right when the screen spends them: `hub/bar_currency.svg` 108 × 26 with `cur_stone.svg` / `cur_jade.svg` 32 px hanging off its left end (copy the Hub's markup), `btn_plus.svg` on Jade.
- **No bottom navigation bar** (the game has none). Secondary screens are full-screen with the back button. The activity tiles appear only on Hub, Train and Battle.
- **Tabs are text only** (decided 2026-10-21): a short outlined label per tab, no icon or hanzi inside; badges (`.bdg`) may sit on a tab.
- **Body**: content sits in kit frames: `.win` (big framed window), `.card` / `.card.sel` (list rows, tiles), `.parch` (formal documents: scrolls, reports, letters, recipes), `.tab` / `.tab.on` (tab strips; icons + a short label), `.btn` / `.btn.red` / `.btn.gold` / `.btn.dark` / `.btn.off` (text buttons, ≥ 48 high), `.field` (inputs), `.banner` and `.ribbon` (section headings and reward titles), `.toast`. Round kit buttons: `btn_back`, `btn_close`, `btn_info`. Toggles and sliders: `toggle_on/off.svg`, `slider_track.svg` + `slider_knob.svg`, `checkbox_on/off.svg`.
- **Modals** (Breakthrough, confirms, unlock cards, offers): dim the screen behind (`rgba(16,6,8,.7)`), centre the panel, close with `btn_close.svg` or a round × button; keep the screen it opens from visible underneath: draw that screen's real background and a few of its key parts, dimmed (screenshots of boards are not assets).

### 3.4 Components (classes in `_base.css`, recipes from the Hub)
- `.st` outlined text, `.st.thin` smaller outline, `.ink` / `.ink2` on parchment, `.lbl` small caps labels.
- `.seal` vermilion stamp (`<span class="seal" style="width:44px;height:44px;font-size:17px">金<br>丹</span>`), `.pseal` red-ink paper seal for parchment.
- `.chip` small gold-rimmed label, `.bdg` red notification badge.
- `.bar` + `.qi` / `.hp` / `.jade` / `.violet` progress bars (a child `<span style="width:62%">`).
- `.slot` item slot: `<span class="slot" style="width:56px;height:56px"><img src="@/art/ui/kit/rarity/rarity_spirit.svg"><img src="@/art/ui/items/swords/jian_t1_iron.svg"><span class="n">3</span></span>`.
- `.rbtn` round dark glyph button (inline stroke SVG inside).
- Rail-icon recipe `.ico` (in the Hub board's own style block) for big illustrated round icons with labels.
- The **Hub's** pillars, portrait frame, name plate, goal bubble, location ribbon, Break Through plaque and activity tiles: copy their markup exactly when a screen shows them.

### 3.5 Art you can use (all real, all ours)
- UI kit: `art/ui/kit/controls/`, `kit/rarity/` (rarity frames, `slot_empty`, element glyphs `el_*`, stat icons `stat_*`), `kit/status/` (realm seals `seal_01_mo … seal_10_ga`, status icons `st_*`), `kit/rewards/` (chests, achievement frames, quest icons, `stamp_claimed`, `tag_new`, `burst_levelup`, `toast_frame`, `ribbon_reward`, `daily_card`), `kit/map/` (nodes, beads, markers, fog, stars, `lock_badge`), `kit/vfx/` (fx sprites). A contact sheet of controls/rewards/map: `C:/Users/Eric/AppData/Local/Temp/claude/C--Users-Eric-Documents-Passion-Projects-idle-cultivation/fb60a4bf-79ad-45a4-a81a-eed2e865d204/scratchpad/boards/kit_sheet.png`.
- Hub kit: `art/ui/hub/` (rail icons, currency bar, portrait frame, plates, ribbons, activity tiles, Break Through plaque).
- 230 item icons: `art/ui/items/{swords,armor,materials,drops,pills,techniques}/` (`ls` them; names match the registry).
- Combat-art VFX: `art/vfx/arts/*.svg`.
- Backgrounds: `art/bg/grounds/` (19 grounds), `art/bg/battle/` (map01–17, dun01–05, tower, each far/mid/near), `art/bg/maps/` (world, 6 regions, `islands/`, `stage/`).
- Hero (official GPT art): `art/masters/hero_official/m_stand_cutout.png`, `m_meditate_cutout.png`, `m_battle_cutout.png`, `m_golden_core_cutout.png`, `m_expressions_cutout.png` and the `f_*` female set. Monsters: `art/monsters/*.png` (B1–B4, m01–m08 families). Use them at the sizes the Hub/Battle boards use; don't stretch.
- **Missing a piece of art?** First look for something that fits. If nothing does, you may draw a **new SVG** under `art/ui/screens/<name>.svg` following `art/ui/UI-STYLE-SPEC.md` exactly (self-contained, ids prefixed with the file name, no text, outline `#2A1008`, light from top-left, painted-icon polish, 2× width/height over the viewBox like the kit). Small decorative motifs (a bagua ring, cloud scrolls, an incense stick) may also be inline SVG in the board. List every new SVG in your report.

### 3.6 Cultivation motifs (keep them consistent, from `content/14-UI-Tutorial.md` §0)
Seal stamps on headers and milestones; ink-wash mountains and xiangyun clouds; meridian chart on the body; the hanging scroll for formal decisions (Breakthrough); the bagua dial for success chance; the incense-stick timeline on the offline report; the jade treasure box for rewards; the wheel of samsara for Rebirth; storm-eye + strike count for Tribulation; rarity knots + element glyph badges on items and site cards.

### 3.7 Motion
Gentle, looping CSS only, and only where the Hub/Battle boards would move: a pulse on the ready action, a bob, slow halo spins, twinkles, rising motes. Everything stops under `prefers-reduced-motion` (already in `_base.css`).

### 3.8 UX rules from the docs (don't break these)
- The main action sits in the bottom half, one-handed. Big round or plaque actions, small round helpers.
- Missing ingredients say where to get them; the action greys out (`.btn.off`) instead of failing.
- Failure screens teach (had vs needed, the exact injury effect and timer, "your level is safe", three fixes). Success screens reward.
- Prices are always the button. Locked things say exactly what unlocks them ("Defeat Thunder Hawk", "Reach NS 1").
- Never a dead end: every screen has back, and every "you can't" has a "go here".

## 4. Report back
When your batch is done, reply with: the files written, one line per screen on what's on it, every assumption or invented value, every new SVG, and anything in the docs that contradicts itself or that you had to decide.
