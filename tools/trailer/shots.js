// The shot list of the 30 s hero cut (store/trailer/SCRIPT.md, draft 1): one entry per storyboard panel, with
// timecodes, the shot, camera and motion, on-screen text, sound (real ids from 11-Audio.md / audio/, NEW = not
// made yet) and the transition out. Used by render.js (writes storyboard.html) and sheet.html (contact sheet).
// Edit here, then `node tools/trailer/render.js storyboard sheet`.

const SHOTS = [
  { n: 1, t0: 0.0, t1: 1.5, beat: 'Hook · past life', key: true,
    shot: 'Wide, low angle. Lin Yue’s past self in the Golden Core robe, graded gold-white, stands on a crag in a blazing aura; a sword of light hangs beside her; the rivals she beat lie as dark shapes on the ridges below. 天下 starts to brush in on the right.',
    camera: 'Locked-off wide, slow push-in (100→106%). Parallax: sky + level-up burst (slow spin) · ridges + rivals · hero · motes. The aura flickers; the burst turns 8°/s.',
    text: '“Once, I stood above all under heaven…” (subtitle, cream) · 天下 brushing in (gold calligraphy, Ma Shan Zheng)',
    sound: 'NEW trl_guqin_open: one deep guqin note + a low choir swell (synth.py guqin + choir pad)',
    trans: 'Push-in continues into a punch-in (cut on motion) → P02',
    art: 'f_golden_core_cutout (gold grade) · burst_levelup.svg · m02_swordsman / m02_guard / m02_zhao / m02_archer / m05_elder (darkened) · SVG sword of light',
    ph: 'Past-life self (graded Golden Core pose), sword of light, aura, fallen rivals' },
  { n: 2, t0: 1.5, t1: 3.0, beat: 'Hook · 天下第一', key: true,
    shot: 'Medium close-up: her face under the crown, the sword of light huge behind her shoulder, 天下第一 complete down the right edge. Peak power.',
    camera: 'Punch-in from P01, then a slow drift up (8 px/frame). Light rays rake down; dust motes stream upward. 1-frame white pop when 一 lands.',
    text: '“Once, I stood above all under heaven…” (held) · 天下第一 complete',
    sound: 'Choir swell peaks · prg_qi_full shimmer under the last brush stroke',
    trans: 'Smash cut to black (2 frames) with a red flash → P03',
    art: 'f_golden_core_cutout (gold grade) · SVG sword of light · calligraphy in Ma Shan Zheng',
    ph: 'Same as P01' },
  { n: 3, t0: 3.0, t1: 4.0, beat: 'Betrayal · the strike', key: true,
    shot: 'Crimson void (F62 frame 2). A faceless hooded shadow with red eyes rises behind her, blade raised over her shoulder; she has not turned. Her gold is already dimming.',
    camera: 'Static, very slow creep-in. The shadow rises 6% into frame; the eyes ignite on frame 4. Embers drift.',
    text: '“…until the one I trusted most struck from behind.” (subtitle, 2 lines)',
    sound: 'Music cuts out · cast_metal pitched −5 st (a blade drawn) · a low breath of wind',
    trans: 'Cut on action: 2-frame white impact flash → P04',
    art: 'f_golden_core_cutout (darkened) · SVG betrayer',
    ph: 'Betrayer silhouette (must stay faceless)' },
  { n: 4, t0: 4.0, t1: 5.0, beat: 'Betrayal · the shatter', key: true,
    shot: 'The blade has landed: she goes to a dark silhouette, the screen cracks in vermilion from the wound outward, and her soul breaks into white shards and paper fragments (the Memory Fragments).',
    camera: 'Hard shake (8 px, 4 frames), then freeze. Cracks draw out from the impact in 6 frames; shards fly outward with motion trails.',
    text: '“…until the one I trusted most struck from behind.” (held)',
    sound: 'prg_fail_crack (glassy crack + low thud) + shield_break (glass shatter) → 0.4 s of silence',
    trans: 'Shatter to white, hold 4 frames, fade from white into morning → P05',
    art: 'f_golden_core_cutout (F62 silhouette filter) · SVG betrayer · SVG cracks and shards',
    ph: 'Cracks, shards (final: an animated shatter)' },
  { n: 5, t0: 5.0, t1: 6.0, beat: 'Waking · the weak body',
    shot: 'Morning in a village hut yard (Humble Hut). Lin Yue in a plain mortal robe, fists clenched, frowning at how weak she is. Cherry petals, soft rays.',
    camera: 'Medium-wide, gentle handheld sway (1–2 px). Petals and motes drift across; rays breathe.',
    text: '“This body… so weak.” (subtitle)',
    sound: 'amb_village (low) · NEW trl_breath: a soft breath in',
    trans: 'Punch-in (scale 1.0→1.3 in 4 frames) → P06',
    art: 'ground00a_humble_hut.svg · f_mortal_stand_cutout',
    ph: '' },
  { n: 6, t0: 6.0, t1: 7.0, beat: 'But I remember everything', key: true, v916: true,
    shot: 'Closer: her eyes come up, confident; a glint flashes at the corner of her eye. The yard falls out of focus. The key line lands in gold.',
    camera: 'Punch-in, then a slow push (100→104%). Rack focus: background blurs 0→7 px. The glint pops on the drum hit.',
    text: '“But I remember everything.” (gold, large) · hold it 0.3 s into the ink wipe',
    sound: 'First beat of the drums (NEW trl_score_30s, cut from mus_title + mus_battle stems) on the glint',
    trans: 'Ink wipe right→left (ui/kit/ink_wipe.dart) on the second drum beat → P07',
    art: 'ground00a_humble_hut.svg (blurred) · f_mortal_stand_cutout · SVG glint',
    ph: 'A mortal close-up with a confident smirk (new hero art); now the stand pose' },
  { n: 7, t0: 7.0, t1: 8.5, beat: 'Cultivate · first taps',
    shot: 'She sits cross-legged in the yard; jade Qi rings pulse out from her dantian. A finger-tap ring lands on her and the first Qi numbers float up: +3, +3, +31.',
    camera: 'Static medium. Rings expand 0.6 s each; numbers rise 60 px and fade (the game’s tap float). Tap rings pulse on each tap.',
    text: 'CULTIVATE (keyword plate, 修炼 seal stamps on) · tap numbers +3 / +31',
    sound: 'prg_meditate_start (singing bowl) · tap_qi on each tap · score: rising guqin arpeggio',
    trans: 'Speed ramp (time-lapse, 4×) on the same framing → P08',
    art: 'ground00a_humble_hut.svg · f_mortal_meditate_cutout · keyword plate + seal',
    ph: '' },
  { n: 8, t0: 8.5, t1: 10.0, beat: 'Cultivate · the numbers climb',
    shot: 'Time-lapse: the light shifts toward dusk, rings stack three deep, Qi streams in; the tap numbers climb +128 → +1.2K (gold).',
    camera: 'Speed ramp 1×→4×→1×; push-in 100→110%. Horizontal qi streaks; numbers pop in bigger each beat.',
    text: 'CULTIVATE (held) · +128 · +1.2K',
    sound: 'tap_qi accelerating · prg_bt_charge build · prg_qi_full on +1.2K',
    trans: 'White qi flash (3 frames) → match cut on the seated pose → P09',
    art: 'ground00a_humble_hut.svg · f_mortal_meditate_cutout',
    ph: '' },
  { n: 9, t0: 10.0, t1: 11.5, beat: 'Breakthrough · the seals stamp', key: true,
    shot: 'Thunderstruck Summit under a tribulation vortex. Still in her mortal robe, she meditates as lightning strikes her; the realm seals stamp across the top one by one: 开脉 → 凝气 → 气海, with 筑基 and 金丹 still empty.',
    camera: 'Static wide; a 4-frame white strobe with each bolt; each seal stamps in (scale 1.7→0.94→1.0, the F71A stampin) with a gold ring.',
    text: 'BREAK THROUGH (plate, 突破 seal) · seals 开脉 凝气 气海',
    sound: 'mus_tribulation drums under · trib_thunder_small + ui_stamp on each seal, building',
    trans: 'Lightning white-out (2 frames) → P10 (the robe changes under the flash)',
    art: 'ground06_thunderstruck_summit.svg · f_mortal_meditate_cutout · kit seals',
    ph: '' },
  { n: 10, t0: 11.5, t1: 13.0, beat: 'Breakthrough · 金丹', key: true, v916: true,
    shot: 'A heavenly beam: she rises standing in the Golden Core robe, flecks of the old mortal cloth burning away as light. 筑基 stamps, then 金丹 lands large with a gold ring.',
    camera: 'Tilt up with her rise; slight push 100→105%. 金丹 stamps with a 6-frame shake and a gold ring expanding.',
    text: 'BREAK THROUGH (held) · 筑基 · 金丹 (large)',
    sound: 'trib_thunder_big + prg_bt_flash + prg_bt_release on 金丹 · head of stg_realm (1.5 s)',
    trans: 'Whip pan right (12 frames of motion streaks) → P11',
    art: 'ground06_thunderstruck_summit.svg · f_golden_core_cutout · kit seals',
    ph: '' },
  { n: 11, t0: 13.0, t1: 15.0, beat: 'Battle · Flying Sword',
    shot: 'Misty Bamboo Grove. Lin Yue in stance sends a Flying Sword volley (three blades) into a Mist Fox; a Wild Boar charges behind it. 18.4K! crit.',
    camera: 'Parallax stage (far / mid / near layers, 0.2 / 0.5 / 1.0). Projectiles fly 0.25 s each (the flying_sword recipe), focus lines on impact, 4-frame hit-stop.',
    text: 'MASTER COMBAT ARTS (plate, 战法 seal) · 18.4K! · 6,240',
    sound: 'Drums full in (score) · cast_metal · hit_metal ×3 · hit_crit',
    trans: 'Whip pan / cut on impact → P12',
    art: 'map01 far/mid/near · f_battle_empty_cutout · m01_mistfox · m01_boar · vfx_flying_sword_proj/impact',
    ph: '' },
  { n: 12, t0: 15.0, t1: 17.0, beat: 'Battle · Vine Bind & loot',
    shot: 'Moonlit Lake. Vine Bind roots a Shell Crab (Root); a Silver Heron goes down in a poof; Spirit Stones and an Earth saber fly on comet trails to the Spirit Stone counter. The F71A strip stamps “Zone cleared”.',
    camera: 'Parallax stage; vines grow in 8 frames; loot arcs to the counter (0.6 s, ease-in), the counter glows and ticks up.',
    text: 'MASTER COMBAT ARTS (held) · Root · 9,870 · 48.2K counter · F71A strip: 三 Zone cleared',
    sound: 'cast_wood · hit_wood · enemy_death · loot_earth · gain_arrive ×3 · ui_stamp (strip)',
    trans: 'The battle dims and the ink band rolls in (the in-game boss entrance) → P13',
    art: 'map03 far/mid/near · f_train_cutout · B3 (Shell Crab) · m03_heron · vfx_vine_bind_ground/impact · cur_stone · rarity_earth + saber_t2_moonlit · bar_currency',
    ph: '' },
  { n: 13, t0: 17.0, t1: 18.5, beat: 'Boss · the silhouette', key: true,
    shot: 'Thunder Peak, dimmed. An ink band with cloud edges rolls across; a vermilion glow swells; the Thunder Hawk’s silhouette rises out of the ink, black and rimmed in red.',
    camera: 'Exactly the game’s boss entrance (boss_intro.dart): dim 0–0.35 s, band 0.15–0.75 s, glow 0.5 s, silhouette rises and settles from 112% (0.6–1.8 s).',
    text: '— (no text: let the silhouette read)',
    sound: 'stg_boss_intro starts at 17.0 (low swell, war drums closing in); the score ducks to 20%',
    trans: 'Silhouette dissolves into colour (0.6 s) → P14',
    art: 'map06 far/mid/near · m06_hawk (silhouette) · ink band',
    ph: '' },
  { n: 14, t0: 18.5, t1: 20.5, beat: 'Boss · 首領', key: true, v916: true,
    shot: 'The hawk bursts into colour; the name plate slides up (“Boss of Thunder Peak” · Thunder Hawk) and the 首領 seal stamps onto its left end with a gold ring.',
    camera: 'Colour resolve 0.6 s; plate slides up 14 px; seal stampin (1.7→0.94→1.0) with the gold ring; 3-frame shake on the gong.',
    text: 'DEFEAT LEGENDARY BOSSES (gold headline) · Boss of Thunder Peak · Thunder Hawk · 首領',
    sound: 'boss_roar_beast at the colour reveal · stg_boss_intro gong at 2.3 s (= 19.3) lands with the seal',
    trans: 'Hard cut on the gong tail, camera shake → P15',
    art: 'map06 (dimmed) · m06_hawk · RegionBanner plate · kit seal',
    ph: '' },
  { n: 15, t0: 20.5, t1: 22.0, beat: 'Boss · the clash', key: true,
    shot: 'Lin Yue lunges in from the left with a Flying Sword thrust as the hawk dives; they meet in a white flash with lightning forking off it. 42.7K!',
    camera: 'Speed ramp: 0.3× on the approach, normal at contact; dutch tilt 4°; heavy shake (12 px) and 3 white frames at contact.',
    text: '— (the headline from P14 holds 0.4 s, then the flash eats it) · 42.7K!',
    sound: 'hit_crit + hit_metal + trib_thunder_big layered · mus_boss crossfades in',
    trans: 'White flash fades into a diagonal split wipe → P16',
    art: 'map06 · f_battle_empty_cutout · m06_hawk · vfx_flying_sword_proj · SVG bolts and flash',
    ph: '' },
  { n: 16, t0: 22.0, t1: 23.5, beat: 'Grow · forge & tempering',
    shot: 'Split frame on a gold diagonal seam. Left: the forge (the F43 anvil) — the hammer sparks on Thunder Hawk’s Talon, an Immortal (gold) blade, +10. Right: Ember Hot Springs, body tempering (Iron Bone 铁骨) in steam.',
    camera: 'Each half moves on its own: forge push-in with a spark burst; springs slow pan left with rising steam. Seam slides 40 px.',
    text: 'GROW STRONGER (plate, 锻造 seal) · Immortal · +10 · 铁骨 Iron Bone',
    sound: 'forge_hammer → forge_success · loot_immortal + stg_rare_drop shimmer · amb_fire steam hiss',
    trans: 'The seam wipes across into a dissolve to the night sky → P17',
    art: 'F43 anvil SVG · leg_thunder_hawks_talon · rarity_immortal · ground04_ember_hot_springs.svg · f_train_cutout · banner + seal',
    ph: '' },
  { n: 17, t0: 23.5, t1: 25.0, beat: 'Grow · even while you sleep', v916: true,
    shot: 'Night turning to dawn over a sea of clouds: the moon arcs to the sun over her meditation (“Up to 8 h offline”), and Spirit Stones, Qi and loot pour in on golden comet tails.',
    camera: 'Time-lapse: the moon travels the dotted arc, the sky grades night→dawn, gains stream in one by one. Slow push-in.',
    text: 'EVEN WHILE YOU SLEEP (plate, 闭关 seal) · Up to 8 h offline · +52.6K · +1.2M Qi',
    sound: 'Score opens out · stg_offline (welcome back) · gain_arrive ticks · ui_coin',
    trans: 'Ink wipe (left→right) into the end card, gong → P18',
    art: 'store scene 6 sky + ridges + clouds · tools/store/cutouts/f_meditate_cutout (cleaned) · cur_stone · res_qi · ore_spirit_crystal · jian_t2_spirit_steel',
    ph: '' },
  { n: 18, t0: 25.0, t1: 30.0, beat: 'End card', key: true, v916: true,
    shot: 'Ink and gold. Lin Yue stands at left; icon B stamps in with a gold ring, then the 修仙 seal and the title Idle Cultivation; the tagline; the CTA plate (Pre-register now / Play free now) and the Google Play badge.',
    camera: 'Locked. Beats: icon stamp 25.2 (ring), seal 25.6, title 25.8, tagline 26.4, CTA 27.0, badge 27.3; hold to 29.8, fade to black.',
    text: 'Idle Cultivation · 修仙 · BECOME THE STRONGEST AGAIN · PRE-REGISTER NOW (or PLAY FREE NOW) · the official Google Play badge',
    sound: 'map_gong as the icon stamps · ui_stamp on 修仙 · NEW trl_guqin_end: the final guqin chord rings out',
    trans: 'Fade to black at 29.8 s',
    art: 'store/play/icon_512.png (icon B) · f_stand_cutout · keyword plate + 启程 seal · store/play/badges/google_play_badge.png (official)',
    ph: '' },
];

/** The 15 s cutdown: [panel, start, end, note]. */
const CUT15 = [
  [2, 0.0, 1.6, 'Hook compressed: open straight on the push-in, line 1 + 天下第一 together'],
  [3, 1.6, 2.3, 'The shadow and the raised blade'],
  [4, 2.3, 3.0, 'Shatter; line 2 spans P03–P04 (1.4 s: tight, see note)'],
  [5, 3.0, 3.5, 'Flash of the hut and the mortal body, no line'],
  [6, 3.5, 5.0, '“But I remember everything.”'],
  [9, 5.0, 6.4, 'Seals 开脉 凝气 气海 stamp at 3× speed'],
  [10, 6.4, 8.0, '金丹 + robe change; BREAK THROUGH'],
  [13, 8.0, 9.0, 'Boss silhouette (stg_boss_intro trimmed to start 0.8 s in)'],
  [14, 9.0, 10.5, 'Colour + 首領 seal on the gong; DEFEAT LEGENDARY BOSSES'],
  [15, 10.5, 12.0, 'Clash, white flash'],
  [18, 12.0, 15.0, 'End card (beats compressed: icon 12.1, title 12.4, CTA 13.0)'],
];

const V_PANELS = [2, 6, 10, 14, 17, 18];

const NEEDS = [
  ['Past-life Lin Yue (P01–P02)', 'A dedicated hero image: the strongest self in gold-white robes, blazing aura, holding a sword of light, low-angle hero pose (GPT, the official style; F and M). Now: the Golden Core pose with a CSS gold grade, an SVG aura and an SVG sword.'],
  ['The betrayer (P03–P04)', 'A faceless hooded figure with red eyes and a long blade, from behind/over her shoulder (GPT, one image, must stay faceless and genderless). Now: an SVG silhouette with ink-smoke edges.'],
  ['Fallen rivals (P01)', 'A painted ridge of defeated cultivators as silhouettes (optional; the darkened Bandit Pass / Fallen Elder cutouts read well enough at trailer speed).'],
  ['The shatter (P04)', 'An animated vermilion crack + shard burst (code: SVG paths animated per frame, F62 frame 2 language). The key frame is drawn; the animation is to build.'],
  ['Mortal close-up, confident smirk (P06)', 'New hero art: the mortal robe, bust shot, eyes up with a small confident smirk (F and M). The stand pose frowns; the board fakes the beat with an eye glint.'],
  ['Lunge / leap pose (P15)', 'Nice to have: a hero leaping or thrusting pose for the clash (the stance pose is rotated 7°).'],
  ['Google Play badge (P18)', 'The official badge art from Google’s badge generator, used under its brand rules (size, clear space, no alteration). Done: the official badge is in (store/play/badges/google_play_badge.png, cropped from the supplied art, unaltered).'],
  ['Trailer audio (NEW ids)', 'trl_guqin_open, trl_breath, trl_score_30s (a 30 s edit built from mus_title + mus_battle + mus_tribulation stems on the beat map above), trl_guqin_end; all synthesised in tools/audio like the rest.'],
  ['Encoding', 'MP4 export needs ffmpeg (not installed: a new tool, ask first). Frames: these panels become animated by stepping &t=0..1 per shot in panel.html.'],
];

const CHANGES = [
  ['“GROW STRONGER — EVEN WHILE YOU SLEEP” split across two panels', 'The full line is 6 words over 3 s of fast cuts; splitting it puts GROW STRONGER on the forge/tempering beat and EVEN WHILE YOU SLEEP on the moon-to-sun beat, so each half matches its picture. The 9:16 frame shows both.'],
  ['Forge and body tempering share one split frame (P16)', 'The script gives the forge, tempering and the moon-to-sun beat 3 s together; a diagonal split shows both progression systems in 1.5 s without a third cut.'],
  ['The forged item is Thunder Hawk’s Talon (Immortal)', 'It is the boss we just beat (05-Equipment, M1), so the forge beat pays off the boss beat.'],
  ['Named the places and enemies', 'Cultivate in the Humble Hut yard (the first Cultivation Ground), breakthrough on Thunderstruck Summit, battle on Misty Bamboo Grove (Mist Fox, Wild Boar) and Moonlit Lake (Shell Crab, Silver Heron), boss on Thunder Peak, tempering at Ember Hot Springs: all maps 1–8 / v1.0.'],
  ['Boss seal is 首領 (traditional)', 'As in the game’s boss entrance (boss_intro.dart). The store screenshot used 首领; the trailer follows the game.'],
  ['Added in-game UI touches', 'The F71A seal strip (“Zone cleared”) and the Spirit Stone counter in P12, the 启程 seal (the game’s Begin seal) on the end card CTA, “Up to 8 h offline” on the moon arc.'],
  ['Timing suggestion', '“This body… so weak.” and “But I remember everything.” get 1 s each in the script; the board holds the key line 0.3 s into the ink wipe. In the 15 s cut, drop “This body… so weak.” and give the key line 1.5 s.'],
];

function fmt(t) { const m = Math.floor(t / 60), s = t - m * 60; return `${m}:${s.toFixed(1).padStart(4, '0')}`; }
const p2 = (n) => String(n).padStart(2, '0');
const hesc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** The full board, store/trailer/storyboard/storyboard.html (images are relative: panels/, panels_9x16/). */
function writeBoard() {
  const total = 30;
  const beats = SHOTS.map((s) => `<a class="seg${s.key ? ' key' : ''}" href="#p${p2(s.n)}" style="flex:${(s.t1 - s.t0).toFixed(2)}" title="P${p2(s.n)} · ${hesc(s.beat)}">${p2(s.n)}</a>`).join('');
  const rows = SHOTS.map((s) => `
  <article class="row" id="p${p2(s.n)}">
    <figure><img src="panels/P${p2(s.n)}.png" alt="Panel ${s.n}: ${hesc(s.beat)}" loading="lazy" width="1920" height="1080">
      ${s.v916 ? `<a class="tag" href="#v${p2(s.n)}">9:16</a>` : ''}</figure>
    <div class="meta">
      <header><span class="no">P${p2(s.n)}</span><span class="tc">${fmt(s.t0)}–${fmt(s.t1)} <i>${(s.t1 - s.t0).toFixed(1)} s</i></span><h3>${hesc(s.beat)}</h3>${s.ph ? '<span class="phb">placeholder art</span>' : ''}</header>
      <dl>
        <dt>Shot</dt><dd>${hesc(s.shot)}</dd>
        <dt>Camera · motion</dt><dd>${hesc(s.camera)}</dd>
        <dt>On-screen text</dt><dd class="txt">${hesc(s.text)}</dd>
        <dt>Sound</dt><dd>${hesc(s.sound).replace(/\b([a-z]+_[a-z0-9_]+)\b/g, '<code>$1</code>').replace(/NEW/g, '<b class="new">NEW</b>')}</dd>
        <dt>Transition</dt><dd>${hesc(s.trans)}</dd>
        <dt>Art</dt><dd class="art">${hesc(s.art)}</dd>
        ${s.ph ? `<dt>Placeholder</dt><dd class="ph">${hesc(s.ph)}</dd>` : ''}
      </dl>
    </div>
  </article>`).join('');
  const cut = CUT15.map(([n, a, b, note]) => `<tr><td><a href="#p${p2(n)}"><img src="panels/P${p2(n)}.png" alt="" loading="lazy"></a></td><td class="no">P${p2(n)}</td><td class="tc">${fmt(a)}–${fmt(b)}</td><td>${(b - a).toFixed(1)} s</td><td>${hesc(note)}</td></tr>`).join('');
  const cutBar = CUT15.map(([n, a, b]) => `<a class="seg" href="#p${p2(n)}" style="flex:${(b - a).toFixed(2)}">${p2(n)}</a>`).join('');
  const vert = V_PANELS.map((n) => { const s = SHOTS[n - 1]; return `<figure class="v" id="v${p2(n)}"><a href="panels_9x16/P${p2(n)}.png"><img src="panels_9x16/P${p2(n)}.png" alt="9:16 panel ${n}" loading="lazy"></a><a href="panels_9x16/P${p2(n)}_safe.png"><img src="panels_9x16/P${p2(n)}_safe.png" alt="9:16 panel ${n} with safe zones" loading="lazy"></a><figcaption><b>P${p2(n)}</b> ${hesc(s.beat)}</figcaption></figure>`; }).join('');
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Trailer Storyboard</title>
<!-- Generated by tools/trailer/render.js from tools/trailer/shots.js. Do not edit by hand. -->
<style>
@font-face{font-family:"Baloo 2";font-weight:800;src:url("../../../game/assets/fonts/Baloo2-ExtraBold.ttf")}
@font-face{font-family:"Nunito";font-weight:700;src:url("../../../game/assets/fonts/Nunito-Bold.ttf")}
@font-face{font-family:"Nunito";font-weight:800;src:url("../../../game/assets/fonts/Nunito-ExtraBold.ttf")}
@font-face{font-family:"Ma Shan Zheng";src:url("../../../game/assets/fonts/MaShanZheng-Regular.ttf")}
:root{--bg:#140A12;--card:#211219;--line:#3A2430;--ink:#F4E6D0;--muted:#B9A28C;--gold:#FFD45A;--gold2:#E8B657;--seal:#C8321E;--jade:#9AFFD8;--pink:#FF8ADB}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;background:var(--bg);color:var(--ink);font:500 16px/1.5 Nunito,system-ui,sans-serif;overflow-wrap:anywhere}
a{color:var(--gold)}
.wrap{max-width:1480px;margin:0 auto;padding:32px 24px 80px}
h1,h2,h3{font-family:"Baloo 2",sans-serif;font-weight:800;margin:0;letter-spacing:.01em}
h1{font-size:44px;line-height:1.05;color:var(--gold)}
h2{font-size:30px;color:var(--gold);margin:56px 0 14px}
.sub{color:var(--muted);max-width:960px;margin:10px 0 0}
.top{display:flex;gap:22px;align-items:center}
.seal{display:grid;place-items:center;width:84px;height:84px;flex:none;border-radius:7px;background:radial-gradient(circle at 35% 30%,#F04A30,#9E1208);border:3px solid #FFE7A0;box-shadow:0 0 0 3px #2A1008,0 4px 0 rgba(0,0,0,.5);color:#FFE7A0;font:36px/0.95 "Ma Shan Zheng",serif;text-align:center;transform:rotate(-6deg)}
.facts{display:flex;flex-wrap:wrap;gap:8px;margin:18px 0 0;padding:0;list-style:none}
.facts li{border:1.5px solid var(--line);border-radius:999px;padding:4px 12px;color:var(--muted);font-size:14px}
.facts b{color:var(--ink)}
.bar{display:flex;gap:2px;margin:22px 0 6px;height:34px}
.seg{display:grid;place-items:center;overflow:hidden;background:#3A1E28;border-radius:4px;color:var(--ink);font:800 13px "Baloo 2";text-decoration:none;min-width:0}
.seg.key{background:#7A3418;color:#FFF3D6}
.seg:hover{outline:2px solid var(--gold)}
.ticks{display:flex;justify-content:space-between;color:var(--muted);font-size:12px}
.row{display:grid;grid-template-columns:minmax(0,1.15fr) minmax(0,1fr);gap:24px;padding:22px;margin:18px 0;background:var(--card);border:1px solid var(--line);border-radius:14px;scroll-margin-top:16px}
figure{margin:0;position:relative}
.row img{display:block;width:100%;height:auto;border-radius:8px;border:1px solid #000}
.tag{position:absolute;right:10px;top:10px;background:#0E070B;border:1.5px solid var(--jade);color:var(--jade);border-radius:6px;padding:1px 8px;font:800 13px "Baloo 2";text-decoration:none}
.meta header{display:flex;flex-wrap:wrap;align-items:baseline;gap:10px 14px;margin-bottom:10px}
.no{font:800 26px "Baloo 2";color:var(--gold)}
.tc{font:700 15px Nunito;color:var(--ink);background:#0E070B;border-radius:6px;padding:2px 8px}
.tc i{color:var(--muted);font-style:normal;margin-left:6px}
.meta h3{font-size:22px;width:100%}
.phb{background:rgba(255,90,205,.12);border:1.5px dashed var(--pink);color:var(--pink);border-radius:6px;padding:0 8px;font:800 12px Nunito;letter-spacing:.08em;text-transform:uppercase}
dl{display:grid;grid-template-columns:132px minmax(0,1fr);gap:7px 14px;margin:0}
dt{color:var(--muted);font:800 12px Nunito;letter-spacing:.08em;text-transform:uppercase;padding-top:3px}
dd{margin:0}
dd.txt{color:#FFE7A0;font-weight:700}
dd.art{color:var(--muted);font-size:14px}
dd.ph{color:var(--pink)}
code{font:600 13px ui-monospace,Consolas,monospace;background:#0E070B;border-radius:4px;padding:0 4px;color:var(--jade)}
b.new{color:#140A12;background:var(--gold);border-radius:4px;padding:0 5px;font-size:12px}
table{width:100%;min-width:560px;border-collapse:collapse;background:var(--card);border-radius:12px;overflow:hidden}
td,th{padding:10px 12px;border-bottom:1px solid var(--line);text-align:left;vertical-align:middle}
th{color:var(--muted);font:800 12px Nunito;letter-spacing:.08em;text-transform:uppercase}
td img{width:180px;display:block;border-radius:5px}
.vgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:18px}
figure.v{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:12px;scroll-margin-top:16px}
figure.v a{display:inline-block;width:calc(50% - 4px)}
figure.v img{width:100%;border-radius:6px;display:block}
figcaption{margin-top:8px;color:var(--muted)}
figcaption b{color:var(--gold);font-family:"Baloo 2"}
.ends{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:18px}
.ends figure{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:12px}
.ends .pair{display:grid;grid-template-columns:minmax(0,3.2fr) minmax(0,1fr);gap:10px;align-items:end}
.ends img{width:100%;border-radius:6px;display:block}
ul.list{padding-left:20px}
ul.list li{margin:8px 0}
ul.list b{color:var(--gold)}
.note{color:var(--muted);font-size:14px}
.tw{overflow-x:auto;border-radius:12px}
@media (max-width:900px){.wrap{padding:24px 16px 60px}.seg{font-size:10px}.bar{gap:1px}h1{font-size:32px}.row{padding:14px}.row{grid-template-columns:1fr}.ends{grid-template-columns:1fr}dl{grid-template-columns:1fr}dt{padding-top:6px}td img{width:110px}}
</style>
</head>
<body>
<div class="wrap">
  <div class="top"><div class="seal">预<br>告</div><div>
    <h1>Idle Cultivation · trailer storyboard</h1>
    <p class="sub">The 30 s hero cut of <code>store/trailer/SCRIPT.md</code> (draft 1, approved), drawn as key frames from the game’s own art: 18 panels at 16:9, six 9:16 frames, a 15 s cutdown and both end cards. Pink tags mark stand-ins for art that does not exist yet. Sources and re-render: <code>tools/trailer/</code> (<code>node tools/trailer/render.js</code>).</p>
  </div></div>
  <ul class="facts"><li><b>30 s</b> hero cut</li><li><b>16:9</b> Google Play promo · YouTube</li><li><b>9:16</b> TikTok · Reels · Shorts · ads</li><li><b>15 s</b> cutdown</li><li>No voice: text carries it, sound-off safe</li><li>v1.0 only: 5 realms MO→GC 9, 8 maps / 8 bosses, combat arts, forge, body tempering, offline ≤ 8 h, no pets</li></ul>

  <h2>Timeline · 30 s</h2>
  <div class="bar">${beats}</div>
  <div class="ticks">${[0, 5, 10, 15, 20, 25, 30].map((t) => `<span>${fmt(t)}</span>`).join('')}</div>
  <p class="note">Orange segments are the key moments (two panels each: the start and the end of the move).</p>

  <h2>Panels</h2>
  ${rows}

  <h2>15 s cutdown</h2>
  <div class="bar">${cutBar}</div>
  <div class="tw"><table><thead><tr><th>Frame</th><th>Panel</th><th>Time</th><th>Length</th><th>Note</th></tr></thead><tbody>${cut}</tbody></table></div>
  <p class="note">Sound: trl_score_30s cut to 15 s (drums from 3.5 s), stg_boss_intro trimmed so its gong lands at 9.5 s with the 首領 seal, gong + final chord on the end card. Line 2 gets 1.4 s; if a test shows it unread, drop it and let the shatter carry the betrayal.</p>

  <h2>9:16 frames</h2>
  <p class="sub">Same beats, characters stacked vertically. All text sits in the top third and inside x 60–930 (clear of the right action column); the end card’s CTA and badge sit above the bottom 20%. Right image of each pair: the safe-zone overlay (red = platform UI, dashed = clear area, blue = the top third).</p>
  <div class="vgrid">${vert}</div>

  <h2>End cards</h2>
  <div class="ends">
    <figure><div class="pair"><img src="panels/P18.png" alt="End card, pre-register, 16:9" loading="lazy"><img src="panels_9x16/P18.png" alt="End card, pre-register, 9:16" loading="lazy"></div><figcaption><b>Pre-register now</b> · before launch (Play pre-registration)</figcaption></figure>
    <figure><div class="pair"><img src="panels/P18_play_free.png" alt="End card, play free, 16:9" loading="lazy"><img src="panels_9x16/P18_play_free.png" alt="End card, play free, 9:16" loading="lazy"></div><figcaption><b>Play free now</b> · at launch</figcaption></figure>
  </div>
  <p class="note">The badge is the official Google Play badge (store/play/badges/google_play_badge.png), unaltered, shown at no more than 1.25× its native size with clear space of at least a quarter of its height.</p>

  <h2>Placeholders and new art needed</h2>
  <ul class="list">${NEEDS.map(([a, b]) => `<li><b>${hesc(a)}</b> · ${hesc(b)}</li>`).join('')}</ul>

  <h2>Changes from the script</h2>
  <ul class="list">${CHANGES.map(([a, b]) => `<li><b>${hesc(a)}</b> · ${hesc(b)}</li>`).join('')}</ul>

  <h2>Contact sheet</h2>
  <p><a href="storyboard_sheet.png">storyboard_sheet.png</a> · all 18 panels with timecodes and text (A3 portrait, 2480 × 3508).</p>
</div>
</body>
</html>
`;
}

if (typeof module !== 'undefined') module.exports = { SHOTS, CUT15, V_PANELS, NEEDS, CHANGES, writeBoard, fmt };
