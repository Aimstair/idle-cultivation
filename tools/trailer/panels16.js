// The 18 key frames of the 30 s hero cut at 16:9 (1920 x 1080). Shot notes live in shots.js.
// Shared scene pieces (sky, aura, betrayal, hut...) take positions so panels916.js can restage them vertically.

// ---- shared pieces --------------------------------------------------------------------------------
/** The past life's sky: F62 frame 1 (crimson to gold), a sun behind the hero, rays, the level-up burst. */
function pastSky(cx, cy, { burst = 1300 } = {}) {
  const g = id('ps');
  svg(`<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#3A1020"/><stop offset=".38" stop-color="#B8402A"/><stop offset=".68" stop-color="#F0A040"/><stop offset="1" stop-color="#FFE0A0"/></linearGradient></defs>
    <rect width="${W}" height="${H}" fill="url(#${g})"/>` + glow(cx, cy, Math.max(W, H) * .5, '#FFF8D0', .95) + rays(cx, cy, 30, Math.max(W, H) * 1.1, '#FFF2C0', .5, 3, .045), 0);
  put(UI + 'kit/rewards/burst_levelup.svg', { x: cx, y: cy, w: burst, ax: .5, ay: .5, z: 2, opacity: .55, blend: 'screen', rot: 8 });
}
/** Ridges at the bottom with the fallen rivals (darkened enemy cutouts) and broken swords between them. */
function fallenRidge(yBase, rivals, { seed = 5 } = {}) {
  const ridge = (sd, base, amp, col, op) => { const r = rng(sd), ph = [r() * 6, r() * 6, r() * 6]; let d = `M-10 ${H + 10} L-10 ${base}`;
    for (let x = -10; x <= W + 10; x += 12) d += ` L${x} ${(base - amp * (.5 * Math.abs(Math.sin(x * .0042 + ph[0])) + .32 * Math.abs(Math.sin(x * .011 + ph[1])) + .18 * Math.sin(x * .026 + ph[2]))).toFixed(1)}`;
    return `<path d="${d} L${W + 10} ${H + 10}Z" fill="${col}" opacity="${op}"/>`; };
  svg(ridge(seed, yBase - 60, 90, '#5A2030', .9), 8);
  rivals.forEach(([src, x, y, h, rot, flip]) => put(MON + src, { x, y, h, rot, flip, ax: .5, ay: .9, z: 9,
    filter: 'brightness(0) drop-shadow(0 0 3px rgba(255,170,90,.75)) drop-shadow(0 0 16px rgba(255,120,60,.35))', opacity: .96 }));
  const r = rng(seed + 9); let sw = '';
  for (let i = 0; i < 7; i++) { const x = W * (.06 + r() * .88), y = yBase + 10 + r() * 60, a = -70 + r() * 140, l = 70 + r() * 70;
    sw += `<g transform="translate(${x.toFixed(0)} ${y.toFixed(0)}) rotate(${(a * .4).toFixed(0)})"><path d="M0 0 V${-l}" stroke="#140610" stroke-width="9" stroke-linecap="round"/><path d="M-14 ${-l * .28} H14" stroke="#140610" stroke-width="8" stroke-linecap="round"/></g>`; }
  svg(ridge(seed + 3, yBase + 40, 70, '#1A0810', 1) + sw, 10);
}
/** The past-life hero: the Golden Core pose in a gold-white grade inside a blazing aura. */
function pastHero(x, y, h, { z = 30, aura = 1 } = {}) {
  const cy = y - h * .52;
  svg(glow(x, cy, h * .62, '#FFC850', .8 * aura, 1.35) + glow(x, cy - h * .05, h * .38, '#FFF6D0', .9 * aura, 1.25) + rays(x, cy, 22, h * 1.1, '#FFE7A0', .35 * aura, 11, .07), z - 6, { blend: 'screen' });
  // flame tongues of the aura (blurred gold licks around her outline)
  const r = rng(17); let fl = '';
  for (let i = 0; i < 26; i++) { const a = -Math.PI / 2 + (r() - .5) * 2.6, rr = h * (.3 + r() * .14), bx = x + Math.cos(a) * rr * .72, by = cy + Math.sin(a) * rr * 1.1, L = h * (.12 + r() * .2);
    fl += `<path d="M${bx - 26} ${by + 20} Q${bx + (r() - .5) * 60} ${by - L * .5} ${bx + (r() - .5) * 30} ${by - L} Q${bx + 20} ${by - L * .4} ${bx + 26} ${by + 20}Z" fill="${r() > .5 ? '#FFD45A' : '#FFF2B0'}" opacity="${(.35 + r() * .4).toFixed(2)}"/>`; }
  svg(`<defs><filter id="fla"><feGaussianBlur stdDeviation="${h * .012}"/></filter></defs><g filter="url(#fla)">${fl}</g>`, z - 4, { blend: 'screen', opacity: aura });
  put(HERO + 'f_golden_core_cutout.png', { x, y, h, z, filter: 'sepia(.62) saturate(1.6) hue-rotate(-10deg) brightness(1.1) contrast(1.04) drop-shadow(0 0 10px rgba(255,240,190,.95)) drop-shadow(0 0 46px rgba(255,200,90,.75))' });
}
/** F62 frame 2's dark crimson void. */
function betrayalSky(cx, cy) {
  const g = id('bs');
  svg(`<defs><radialGradient id="${g}" cx="${cx}" cy="${cy}" r="${Math.hypot(W, H) * .62}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#4A1A2E"/><stop offset=".55" stop-color="#140810"/><stop offset="1" stop-color="#050204"/></radialGradient></defs>
    <rect width="${W}" height="${H}" fill="url(#${g})"/>` + motes(40, 0, 0, W, H, 33, '#FF6A4A', '#FFD0C0', .6), 0);
}
/** The village hut ground (ground00a_humble_hut) at morning, with F62 frame 3's sun rays. */
function hut(s, ox, oy, { blur = 0, dim = 0 } = {}) {
  ground('ground00a_humble_hut', { s, ox, oy, z: 0, filter: blur ? `blur(${blur}px) brightness(${1 - dim})` : (dim ? `brightness(${1 - dim})` : '') });
  const g = id('hr');
  svg(`<defs><linearGradient id="${g}" x1="${W}" y1="0" x2="${W * .2}" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFF0C0" stop-opacity=".75"/><stop offset="1" stop-color="#FFF0C0" stop-opacity="0"/></linearGradient>
    <filter id="${g}b"><feGaussianBlur stdDeviation="18"/></filter></defs>
    <g filter="url(#${g}b)"><path d="M${W} ${-H * .1} L${W} ${H * .15} L${W * .25} ${H * 1.1} L${W * .12} ${H * 1.05}Z" fill="url(#${g})"/>
    <path d="M${W} ${H * .22} L${W} ${H * .32} L${W * .45} ${H * 1.1} L${W * .36} ${H * 1.1}Z" fill="url(#${g})" opacity=".8"/></g>`, 3, { blend: 'screen' });
  svg(`<rect width="${W}" height="${H}" fill="#281410" opacity=".22"/>`, 2);
}

// ---- the panels ---------------------------------------------------------------------------------
const P16 = {
  1() { // HOOK A · the strongest under heaven, wide: on the peak above the fallen
    pastSky(960, 470);
    fallenRidge(930, [['m02_swordsman.png', 330, 1010, 300, -78, false], ['m02_guard.png', 560, 1060, 280, 70, true], ['m02_zhao.png', 1430, 1040, 330, 76, true],
      ['m02_archer.png', 1650, 1070, 260, -72, false], ['m05_elder.png', 220, 1090, 250, 84, true]]);
    // her crag
    svg(`<path d="M690 1090 L760 960 Q820 905 900 900 L1030 896 Q1110 905 1160 960 L1250 1090Z" fill="#1A0810"/><path d="M760 960 Q820 905 900 900 L1030 896 Q1110 905 1160 960" fill="none" stroke="#FFB060" stroke-width="4" opacity=".6"/>`, 11);
    pastHero(960, 930, 820, { z: 30 });
    swordOfLight(1235, 640, 560, 24, 33);
    svg(motes(60, 200, 80, 1720, 900, 3, '#FFD45A', '#FFF6C8', 1.1), 40, { blend: 'screen' });
    calligraphy('天下第一', 1700, 250, 168, { shown: 1 });
    vignette(.45);
    subtitle('“Once, I stood above all under heaven…”', { y: 1010, size: 62 });
    placeholder(['Past-life self = Golden Core pose, gold grade, SVG aura', 'Sword of light: SVG · rivals: darkened enemy cutouts']);
  },
  2() { // HOOK B · push in: the face, the sword of light, 天下第一 complete
    pastSky(820, 380, { burst: 1800 });
    pastHero(820, 1515, 1500, { z: 30 });
    swordOfLight(1270, 1010, 940, 21, 27);
    svg(motes(80, 0, 0, W, H, 7, '#FFD45A', '#FFF6C8', 1.4) + streaks(40, 0, 0, W, H, -90, 160, '#FFF2C0', .35, 4, 3), 40, { blend: 'screen' });
    calligraphy('天下第一', 1680, 215, 172, { shown: 4 });
    vignette(.5);
    subtitle('“Once, I stood above all under heaven…”', { y: 1010, size: 62 });
    placeholder(['Past-life self = Golden Core pose, gold grade', 'Aura, sword of light: SVG']);
  },
  3() { // BETRAYAL · the shadow strikes from behind
    betrayalSky(900, 360);
    // the shadow rises behind her, the blade raised over her shoulder
    svg(glow(820, 420, 620, '#C21E10', .45, 1.2), 15, { blend: 'screen' });
    svg(betrayer(820, 1240, 1240, { hx: 905, hy: 150, bx: 1165, by: 390 }), 20);
    const hx = 1230, hy = 1090, hh = 900;
    svg(glow(hx, hy - hh * .52, hh * .5, '#FFC850', .4, 1.3), 24, { blend: 'screen' });
    put(HERO + 'f_golden_core_cutout.png', { x: hx, y: hy, h: hh, z: 30, filter: 'sepia(.4) saturate(1.15) brightness(.74) contrast(1.06) drop-shadow(0 0 6px rgba(255,210,120,.85)) drop-shadow(0 0 30px rgba(255,170,80,.45))' });
    svg(glow(1150, 380, 60, '#FFFFFF', .9) + glow(1150, 380, 160, '#FF8A6A', .35), 34, { blend: 'screen' });
    svg(motes(30, 400, 0, 1700, 900, 37, '#FF6A4A', '#FFD0C0', .7), 40, { blend: 'screen' });
    vignette(.6);
    subtitle(['“…until the one I trusted most', 'struck from behind.”'], { y: 1015, size: 58 });
    placeholder(['Betrayer: faceless SVG silhouette (new art needed;', 'must stay faceless: no features, only red eyes)']);
  },
  4() { // SHATTER · the screen cracks in vermilion, the soul breaks into white shards
    betrayalSky(900, 360);
    // the blade has come down: the shadow lunges, she goes dark, the soul shatters out of her
    svg(betrayer(860, 1240, 1240, { hx: 1010, hy: 470, bx: 1250, by: 650, rim: .8 }), 20, { opacity: .8 });
    const ix = 1185, iy = 610;
    put(HERO + 'f_golden_core_cutout.png', { x: 1230, y: 1090, h: 900, z: 30, filter: 'brightness(.18) sepia(1) saturate(3) hue-rotate(-20deg) drop-shadow(0 0 8px rgba(255,200,80,.8)) drop-shadow(0 0 24px rgba(255,160,60,.5))' });
    svg(`<rect width="${W}" height="${H}" fill="#C21E10" opacity=".2"/>`, 32, { blend: 'screen' });
    svg(glow(ix, iy, 420, '#FFFFFF', .8) + glow(ix, iy, 140, '#FFFFFF', 1), 45, { blend: 'screen' });
    svg(shards(ix, iy, 42, 980, 4, { size: 1, paper: .22 }), 50);
    svg(cracks(ix, iy, 21, { n: 7, R: 1700, depth: 2, w: 1.1 }), 60);
    vignette(.65);
    subtitle(['“…until the one I trusted most', 'struck from behind.”'], { y: 1015, size: 58 });
    placeholder(['Cracks and shards: SVG (final: animated shatter,', 'F62 frame 2 language)']);
  },
  5() { // WAKING · a village hut at morning, a weak mortal body
    hut(5.6, -40, -1090);
    put(HERO + 'f_mortal_stand_cutout.png', { x: 1180, y: 1200, h: 1040, z: 30, filter: 'saturate(.85) ' + lift('rgba(255,226,170,.4)', 'rgba(40,20,10,.45)') });
    svg(motes(30, 600, 100, 1900, 800, 51, '#FFF0C0', '#FFFFFF', .7), 40, { blend: 'screen' });
    vignette(.4);
    subtitle('“This body… so weak.”', { y: 1010, size: 66 });
  },
  6() { // "BUT I REMEMBER EVERYTHING." · push in, the eyes, a glint
    hut(7.2, -260, -1520, { blur: 7, dim: .12 });
    const x = 720, top = -70, h = 1448, w = 777;
    svg(glow(x + 140, 300, 520, '#FFE2AA', .45), 20, { blend: 'screen' });
    put(HERO + 'f_mortal_stand_cutout.png', { x, y: top + h, h, z: 30, filter: 'drop-shadow(0 0 10px rgba(255,226,170,.6)) drop-shadow(0 30px 40px rgba(30,14,8,.5))' });
    // the glint in her eye (eyes at about x .63 / .5 and y .29 of the cutout)
    const ex = x - w / 2 + .79 * w, ey = top + .275 * h;
    svg(glow(ex, ey, 50, '#FFF6C8', .9) + `<path d="M${ex} ${ey - 44} L${ex + 5} ${ey - 5} L${ex + 44} ${ey} L${ex + 5} ${ey + 5} L${ex} ${ey + 44} L${ex - 5} ${ey + 5} L${ex - 44} ${ey} L${ex - 5} ${ey - 5}Z" fill="#FFFFFF"/>`
      + motes(40, 900, 60, 1900, 900, 61, '#FFD45A', '#FFF6C8', .9), 40, { blend: 'screen' });
    vignette(.5);
    svg(display('“But I remember', 1450, 470, 120, { face: 'gold', maxW: 860 }).s + display('everything.”', 1450, 610, 120, { face: 'gold', maxW: 860 }).s, 85);
    placeholder(['Needs: a mortal close-up with a confident smirk', '(new hero art); now: mortal stand + an SVG eye glint'], { bottom: true, y: 36 });
  },
  7() { // CULTIVATE A · cross-legged in the yard, the first taps: +3, +3, +31
    cultivateScene({ h: 700, base: 905, rings: [[250, 52, .75]], pulse: [[150, .8], [230, .45]], hx: 960 });
    svg(num('+3', 760, 420, 78, '#C8FBFF', -6) + num('+3', 1170, 330, 78, '#C8FBFF', 5) + num('+31', 1230, 520, 104, '#9AFFD8', -4)
      + num('+3', 700, 260, 58, '#C8FBFF', 4), 70, { opacity: .98 });
    tapMark(1010, 600, 1);
    inkBottom(870, { seed: 7 });
    plate('CULTIVATE', '修炼', 960, 975, 780, { k: .74 });
  },
  8() { // CULTIVATE B · speed ramp: rings stacking, qi pouring in, +128 -> +1.2K
    cultivateScene({ h: 790, base: 905, rings: [[260, 56, .8], [380, 82, .65], [500, 108, .45]], pulse: [[180, .9], [300, .6], [420, .35]], hx: 960, dusk: true });
    svg(streaks(70, 0, 0, W, 820, 0, 220, '#BFFFEA', .45, 81, 3), 15, { blend: 'screen' });
    svg(num('+128', 640, 380, 108, '#9AFFD8', -5) + num('+128', 1300, 300, 92, '#9AFFD8', 6) + num('+1.2K', 1290, 520, 176, '#FFD45A', -4)
      + num('+31', 600, 600, 64, '#C8FBFF', 3) + num('+1.2K', 700, 180, 96, '#FFD45A', 4), 70);
    tapMark(1000, 590, 1.2);
    inkBottom(870, { seed: 7 });
    plate('CULTIVATE', '修炼', 960, 975, 780, { k: .74 });
  },
  9() { // BREAKTHROUGH A · tribulation lightning, the realm seals stamp: 开脉 凝气 气海 (筑基 金丹 still empty)
    tribulation({ hero: 'mortal' });
    sealRow(3);
    inkBottom(880, { seed: 9 });
    plate('BREAK THROUGH', '突破', 960, 980, 820, { k: .74 });
  },
  10() { // BREAKTHROUGH B · 金丹 stamps, the robe turns from mortal cloth to the Golden Core robe
    tribulation({ hero: 'core' });
    sealRow(5);
    inkBottom(880, { seed: 9 });
    plate('BREAK THROUGH', '突破', 960, 980, 820, { k: .74 });
  },
  11() { // BATTLE A · Misty Bamboo Grove: a Flying Sword volley into a Mist Fox
    stage('map01', { s: 2.56, ox: -40, oy: -260 });
    svg(`<rect width="${W}" height="${H}" fill="#06140E" opacity=".3"/>`, 4);
    svg(speed(1480, 560, 120, 300, '#FFFFFF', .22, 3), 5);
    svg(glow(1480, 560, 560, '#BFE6FF', .5), 6, { blend: 'screen' });
    put(MON + 'm01_mistfox.png', { x: 1530, y: 760, h: 430, z: 20, filter: lift('rgba(200,230,255,.35)') });
    put(MON + 'm01_boar.png', { x: 1640, y: 1010, h: 380, z: 22, filter: lift('rgba(255,240,200,.3)') });
    put(HERO + 'f_battle_empty_cutout.png', { x: 470, y: 1090, h: 940, z: 30, filter: lift('rgba(190,230,255,.45)') });
    // three swords in a volley (recipe flying_sword: proj anchor .85/.5), trails of qi behind them
    [[1350, 520, 420, 6, 1], [1180, 640, 380, 10, .85], [1010, 420, 360, 2, .75]].forEach(([x, y, w, rot, o], i) => {
      svg(`<path d="M${x - w * 1.6} ${y + w * .05 * (i - 1)} L${x - w * .5} ${y}" stroke="#CFF0FF" stroke-width="${w * .06}" stroke-linecap="round" opacity="${.5 * o}"/>`, 31, { blend: 'screen', filter: 'blur(6px)' });
      put(VFX + 'vfx_flying_sword_proj.svg', { x, y, w, ax: .85, ay: .5, rot, z: 32, opacity: o, filter: 'drop-shadow(0 0 22px rgba(200,235,255,.95))' }); });
    put(VFX + 'vfx_flying_sword_impact.svg', { x: 1470, y: 560, w: 330, ax: .5, ay: .5, z: 33, blend: 'screen' });
    svg(motes(50, 700, 200, 1900, 900, 31, '#CFF0FF', '#FFFFFF'), 40, { blend: 'screen' });
    svg(num('18.4K!', 1520, 300, 150, '#FFD45A', -6) + num('6,240', 1730, 640, 84, '#FFFFFF', 4), 70);
    inkBottom(900, { seed: 11 });
    plate('MASTER COMBAT ARTS', '战法', 960, 990, 900, { k: .7 });
  },
  12() { // BATTLE B · Moonlit Lake: Vine Bind roots a Shell Crab, a heron falls, the loot flies to the counter
    stage('map03', { s: 2.56, ox: -60, oy: -270 });
    svg(`<rect width="${W}" height="${H}" fill="#0A1030" opacity=".22"/>`, 4);
    put(MON + 'B3.png', { x: 1240, y: 900, h: 380, z: 20, filter: lift('rgba(200,255,200,.3)') });
    put(VFX + 'vfx_vine_bind_ground.svg', { x: 1240, y: 930, w: 620, z: 21, opacity: .95 });
    put(VFX + 'vfx_vine_bind_impact.svg', { x: 1240, y: 760, w: 380, ax: .5, ay: .5, z: 22, blend: 'screen' });
    // the heron going down: a soft poof with sparkles (enemy_death)
    put(MON + 'm03_heron.png', { x: 1690, y: 640, h: 360, z: 18, opacity: .45, filter: 'brightness(1.6) saturate(.4) blur(2px)' });
    const r = rng(12); let poof = '';
    for (let i = 0; i < 12; i++) { const a = r() * Math.PI * 2, d = 40 + r() * 120; poof += `<circle cx="${1690 + Math.cos(a) * d}" cy="${520 + Math.sin(a) * d * .8}" r="${40 + r() * 50}" fill="#FFFFFF" opacity="${.35 + r() * .35}"/>`; }
    svg(`<g filter="url(#pf)">${poof}</g><defs><filter id="pf"><feGaussianBlur stdDeviation="10"/></filter></defs>` + motes(30, 1550, 380, 1850, 700, 13, '#FFFFFF', '#FFFFFF', 1.1), 19);
    put(HERO + 'f_train_cutout.png', { x: 440, y: 1090, h: 900, z: 30, filter: lift('rgba(170,255,190,.45)') });
    svg(glow(760, 560, 160, '#9BE07C', .7), 31, { blend: 'screen' });
    // loot on comet trails to the Spirit Stone counter top-right
    const cx = 1660, cy = 92;
    const loot = [['hub/cur_stone', 1590, 330, 90], ['hub/cur_stone', 1480, 250, 74], ['hub/cur_stone', 1700, 230, 64]];
    svg(loot.map(([, x, y, w]) => { const g = id('lt'); return `<defs><linearGradient id="${g}" x1="1690" y1="520" x2="${x}" y2="${y}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#9AE8FF" stop-opacity="0"/><stop offset="1" stop-color="#E8FBFF" stop-opacity=".9"/></linearGradient></defs>
      <path d="M1690 520 Q${(1690 + x) / 2 - 80} ${(520 + y) / 2} ${x} ${y}" stroke="url(#${g})" stroke-width="${w * .3}" fill="none" stroke-linecap="round" style="filter:blur(3px)"/>`; }).join('')
      + `<path d="M1590 330 Q1650 200 ${cx - 120} ${cy + 10}" stroke="#E8FBFF" stroke-width="5" fill="none" stroke-dasharray="4 16" stroke-linecap="round" opacity=".8"/>`, 34);
    loot.forEach(([p, x, y, w], i) => put(UI + p + '.svg', { x, y, w, ax: .5, ay: .5, rot: [-10, 8, 14][i], z: 36, filter: 'drop-shadow(0 0 14px rgba(160,230,255,.9))' }));
    put(UI + 'kit/rarity/rarity_earth.svg', { x: 1420, y: 430, w: 150, ax: .5, ay: .5, rot: -8, z: 36, filter: 'drop-shadow(0 0 26px #3B7FE0) drop-shadow(0 8px 10px rgba(0,0,0,.5))' });
    put(UI + 'items/swords/saber_t2_moonlit.svg', { x: 1420, y: 428, w: 130, ax: .5, ay: .5, rot: -8, z: 37 });
    counter(cx, cy, '48.2K', 1.9);
    svg(num('Root', 1240, 640, 70, '#9BE07C', -4) + num('9,870', 1060, 560, 88, '#FFFFFF', -3), 70);
    strip('三', 'Zone cleared', 760, 60, 2.1);
    inkBottom(900, { seed: 12 });
    plate('MASTER COMBAT ARTS', '战法', 960, 990, 900, { k: .7 });
  },
  13() { // BOSS A · the battle dims, the ink band rolls across, the Thunder Hawk's silhouette rises
    bossStage();
    inkBand(150, 960, { z: 12, seed: 3 });
    bossHawk({ x: 960, y: 930, h: 800, phase: 'silhouette' });
  },
  14() { // BOSS B · the silhouette bursts into colour, the name plate, the 首領 seal stamps with a gold ring
    bossStage();
    inkBand(150, 960, { z: 12, seed: 3 });
    bossHawk({ x: 960, y: 880, h: 720, phase: 'colour' });
    bossPlate(960, 885, 1);
    svg(display('DEFEAT LEGENDARY BOSSES', 960, 118, 104, { face: 'gold', maxW: 1500 }).s, 90);
  },
  15() { // BOSS C · the clash: Lin Yue and the hawk meet in a white flash
    stage('map06', { s: 2.56, ox: -40, oy: -300 });
    svg(`<rect width="${W}" height="${H}" fill="#1A1430" opacity=".35"/>`, 4);
    const fx = 990, fy = 470;
    svg(speed(fx, fy, 160, 260, '#FFFFFF', .45, 15) + glow(fx, fy, 900, '#D8E8FF', .55), 6, { blend: 'screen' });
    put(MON + 'm06_hawk.png', { x: 1420, y: 960, h: 900, rot: -14, z: 20, filter: 'drop-shadow(0 0 40px rgba(140,190,255,.7)) drop-shadow(0 30px 40px rgba(0,0,0,.5))' });
    svg(streaks(40, 1300, 100, 1920, 900, 200, 260, '#E8F0FF', .5, 21, 4), 21, { blend: 'screen' });
    put(HERO + 'f_battle_empty_cutout.png', { x: 600, y: 1040, h: 900, rot: -7, z: 30, filter: lift('rgba(190,230,255,.6)') });
    svg(streaks(40, 0, 200, 560, 1000, 200, 240, '#E8F0FF', .5, 23, 4), 31, { blend: 'screen' });
    svg(bolt(1150, 120, fx + 40, fy, 31, { jag: 50, w: 9, glowCol: '#7AAEFF', body: '#CFE2FF', forks: 2 }) + bolt(1700, 60, fx + 60, fy + 20, 37, { jag: 60, w: 7, glowCol: '#7AAEFF', body: '#CFE2FF', forks: 1 }), 34, { blend: 'screen' });
    put(VFX + 'vfx_flying_sword_proj.svg', { x: fx + 20, y: fy + 10, w: 420, ax: .85, ay: .5, rot: -18, z: 35, filter: 'drop-shadow(0 0 26px rgba(220,240,255,1))' });
    // the white flash: a four-point star and a bloom that eats both silhouettes' edges
    const st = (k, o) => `<path d="M${fx} ${fy - k} L${fx + k * .09} ${fy - k * .09} L${fx + k * 1.4} ${fy} L${fx + k * .09} ${fy + k * .09} L${fx} ${fy + k} L${fx - k * .09} ${fy + k * .09} L${fx - k * 1.4} ${fy} L${fx - k * .09} ${fy - k * .09}Z" fill="#FFFFFF" opacity="${o}"/>`;
    svg(glow(fx, fy, 520, '#FFFFFF', 1) + glow(fx, fy, 220, '#FFFFFF', 1) + st(520, .95) + st(300, 1) + ring(fx, fy, 260, '#FFFFFF', 6, .7, .55), 50, { blend: 'screen' });
    svg(num('42.7K!', 1480, 230, 160, '#FFD45A', 7), 70);
    vignette(.4);
  },
  16() { // GROW A · split frame: the forge hammer sparks on an Immortal blade | body tempering at the Ember Hot Springs
    // right half: Ember Hot Springs
    ground('ground04_ember_hot_springs', { s: 2.75, ox: 860, oy: -520, z: 0 });
    svg(glow(1450, 560, 520, '#FF9A50', .4), 2, { blend: 'screen' });
    put(HERO + 'f_train_cutout.png', { x: 1420, y: 1010, h: 820, z: 6, filter: 'drop-shadow(0 0 18px rgba(255,150,80,.7)) drop-shadow(0 26px 30px rgba(0,0,0,.5))' });
    const r = rng(161); let steam = '';
    for (let i = 0; i < 14; i++) steam += `<ellipse cx="${1050 + r() * 870}" cy="${700 + r() * 300}" rx="${120 + r() * 160}" ry="${40 + r() * 50}" fill="#FFF2E8" opacity="${.18 + r() * .2}"/>`;
    svg(`<defs><filter id="stm"><feGaussianBlur stdDeviation="22"/></filter></defs><g filter="url(#stm)">${steam}</g>` + ring(1410, 600, 300, '#FF8A3A', 5, .55, .3) + ring(1410, 600, 400, '#FFB060', 3, .35, .3)
      + motes(40, 1100, 150, 1900, 900, 162, '#FF9A40', '#FFF2A0', 1), 7, { blend: 'screen' });
    svg(bannerSvg(1700, 150, 330, 76, 'Iron Bone', 44, { col: '#FFD45A' }), 8);
    seal('铁骨', 1520, 152, 104, -7, 9);
    // left half: the forge, clipped by the diagonal
    const clip = 'polygon(0 0, 1120px 0, 880px 1080px, 0 1080px)';
    const L = el('div', 'L', 10); Object.assign(L.style, { width: W + 'px', height: H + 'px', clipPath: clip, overflow: 'hidden' });
    L.innerHTML = `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}"><defs><radialGradient id="fg" cx="520" cy="700" r="1100" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#7A2E1E"/><stop offset=".45" stop-color="#3A1418"/><stop offset="1" stop-color="#120608"/></radialGradient></defs><rect width="${W}" height="${H}" fill="url(#fg)"/></svg>`;
    const forge = (z) => { const d = el('div', 'L', z); Object.assign(d.style, { width: W + 'px', height: H + 'px', clipPath: clip }); return d; };
    pic(BG + 'battle/map04_far.svg', { x: -300, y: -200, w: 1920, h: 1378, z: 11, opacity: .25, filter: 'saturate(.4) brightness(.6)' }).style.clipPath = 'polygon(300px 200px, 1420px 200px, 1180px 1280px, 300px 1280px)';
    // the board's anvil (design/screens/F43_Forge.dc.html), drawn at x3.2
    const A = forge(12);
    A.innerHTML = `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}"><g transform="translate(-100 300) scale(3.2)">
      <defs><linearGradient id="f43ir" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#E4DEEC"/><stop offset=".5" stop-color="#8A8E98"/><stop offset="1" stop-color="#3E424C"/></linearGradient>
        <linearGradient id="f43face" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#FFFFFF"/><stop offset=".5" stop-color="#C8CED8"/><stop offset="1" stop-color="#7E8698"/></linearGradient>
        <linearGradient id="f43wd" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8A4A26"/><stop offset="1" stop-color="#3A190C"/></linearGradient>
        <linearGradient id="f43hd" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF6C8"/><stop offset=".5" stop-color="#FFD45A"/><stop offset="1" stop-color="#9A5E14"/></linearGradient>
        <radialGradient id="f43hot" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#FFF2A0"/><stop offset=".5" stop-color="#FFA020" stop-opacity=".8"/><stop offset="1" stop-color="#E8301A" stop-opacity="0"/></radialGradient></defs>
      <ellipse cx="195" cy="188" rx="96" ry="12" fill="#120604" opacity=".6"/>
      <path d="M130 150 H260 L254 190 H136Z" fill="url(#f43wd)" stroke="#2A1008" stroke-width="3" stroke-linejoin="round"/>
      <path d="M140 160 h18 M150 176 h26 M228 162 h14 M222 178 h20" stroke="#2A1008" stroke-width="2" stroke-linecap="round" opacity=".6"/>
      <path d="M160 132 H230 L236 152 H154Z" fill="url(#f43ir)" stroke="#2A1008" stroke-width="3" stroke-linejoin="round"/>
      <path d="M172 116 H218 V132 H172Z" fill="#6E7482" stroke="#2A1008" stroke-width="2.5"/>
      <path d="M96 102 C96 94 104 90 114 90 H282 C296 90 304 96 304 104 V110 C304 114 300 116 294 116 H130 C116 116 104 112 96 102Z" fill="url(#f43ir)" stroke="#2A1008" stroke-width="3" stroke-linejoin="round"/>
      <path d="M118 94 H280" stroke="url(#f43face)" stroke-width="3" stroke-linecap="round" opacity=".9"/>
      <ellipse cx="200" cy="92" rx="52" ry="7" fill="url(#f43hot)"/>
      <g transform="translate(14 -14)"><path d="M292 152 L238 76" stroke="#2A1008" stroke-width="12" stroke-linecap="round"/><path d="M292 152 L238 76" stroke="url(#f43wd)" stroke-width="7" stroke-linecap="round"/>
        <g transform="rotate(-54 236 70)"><rect x="210" y="56" width="52" height="28" rx="5" fill="url(#f43hd)" stroke="#2A1008" stroke-width="3"/><rect x="216" y="61" width="18" height="6" rx="2" fill="#FFFFFF" opacity=".75"/></g></g></g></svg>`;
    // the Immortal blade on the anvil, the hit's spark burst, the rarity glint above
    const B = forge(13);
    B.innerHTML = `<img src="${UI}items/swords/leg_thunder_hawks_talon.svg" style="position:absolute;left:300px;top:330px;width:380px;transform:rotate(-38deg);filter:drop-shadow(0 0 30px rgba(255,190,80,.95))">`;
    waits.push(new Promise((res) => { const i = B.querySelector('img'); i.onload = res; i.onerror = res; }));
    const fx = 560, fy = 580, r2 = rng(166); let sp = '';
    for (let i = 0; i < 60; i++) { const a = -Math.PI * (.05 + r2() * .9), r0 = 20 + r2() * 90, Ls = 60 + r2() * 260;
      sp += `<path d="M${(fx + r0 * Math.cos(a)).toFixed(0)} ${(fy + r0 * Math.sin(a)).toFixed(0)} l${(Ls * Math.cos(a)).toFixed(0)} ${(Ls * Math.sin(a)).toFixed(0)}" stroke="url(#spk)" stroke-width="${(2 + r2() * 5).toFixed(1)}" stroke-linecap="round"/>`; }
    const S = forge(14); S.style.mixBlendMode = 'screen';
    S.innerHTML = `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}"><defs><linearGradient id="spk" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#FFF6C8"/><stop offset="1" stop-color="#FF8A20" stop-opacity="0"/></linearGradient></defs>
      ${glow(fx, fy, 420, '#FF9A30', .85) + glow(fx, fy, 150, '#FFFFFF', 1) + sp + rays(500, 220, 20, 600, '#FFE7A0', .4, 7)}</svg>`;
    put(UI + 'kit/rarity/rarity_immortal.svg', { x: 500, y: 210, w: 200, ax: .5, ay: .5, rot: 6, z: 15, filter: 'drop-shadow(0 0 34px #FFB030) drop-shadow(0 10px 12px rgba(0,0,0,.6))' });
    put(UI + 'items/swords/leg_thunder_hawks_talon.svg', { x: 500, y: 206, w: 176, ax: .5, ay: .5, rot: 6, z: 16 });
    svg(bannerSvg(500, 345, 230, 62, 'Immortal', 38, { col: '#FFD45A', cords: false }) + bannerSvg(690, 140, 120, 60, '+10', 40, { col: '#9BE07C', cords: false }), 17);
    // the split's edge: a gold seam
    svg(`<path d="M1120 0 L880 1080" stroke="#2A1008" stroke-width="16"/><path d="M1120 0 L880 1080" stroke="#FFD45A" stroke-width="7"/><path d="M1120 0 L880 1080" stroke="#FFF6C8" stroke-width="2"/>`, 20);
    inkBottom(905, { seed: 16 });
    plate('GROW STRONGER', '锻造', 960, 990, 820, { k: .72 });
  },
  17() { // GROW B · the moon arcs to the sun over her meditation; gains pour in (offline, up to 8 h)
    sleepScene({ hx: 960, base: 880, h: 720 });
    inkBottom(905, { seed: 17 });
    plate('EVEN WHILE YOU SLEEP', '闭关', 960, 990, 980, { k: .72 });
  },
  18() { // END CARD · icon B and 修仙 Idle Cultivation stamp in with a gold ring; tagline; CTA; store badge
    endCard();
  },
};

// ---- boss, sleep and end-card builders (shared with the 9:16 frames) --------------------------------
/** Thunder Peak, dimmed for the boss entrance (rgba(11,6,16,.62)). */
function bossStage({ s = 2.56, ox = -40, oy = -300 } = {}) {
  stage('map06', { s, ox, oy });
  svg(`<rect width="${W}" height="${H}" fill="rgb(11,6,16)" opacity=".62"/>`, 10);
}
/** The hawk in the boss entrance: 'silhouette' (black, rimmed in red, rising from 112%) or 'colour'. */
function bossHawk({ x, y, h, phase }) {
  svg(glow(x, y - h * .5, h * .62, '#F04A30', .7) + glow(x, y - h * .5, h * .3, '#C21E10', .4), 14, { blend: 'screen' });
  if (phase === 'silhouette') {
    put(MON + 'm06_hawk.png', { x, y, h, z: 15, scale: 1.12, filter: 'brightness(0) drop-shadow(0 0 4px #FF4A2A) drop-shadow(0 0 22px rgba(255,74,42,.85))' });
  } else {
    put(MON + 'm06_hawk.png', { x, y, h, z: 15, filter: 'drop-shadow(0 0 26px rgba(255,74,42,.55)) drop-shadow(0 0 60px rgba(140,190,255,.35))' });
    svg(motes(30, x - h * .6, y - h, x + h * .6, y, 141, '#BFE0FF', '#FFFFFF', .9), 16, { blend: 'screen' });
  }
}
/** The name plate under the boss ("Boss of Thunder Peak" above a RegionBanner) and the 首領 seal on its left
    end with the gold ring it sends out (boss_intro.dart). k scales it. */
function bossPlate(cx, top, k) {
  const pw = 500 * k, ph = 84 * k;
  svg(`<text x="${cx}" y="${top + 6 * k}" text-anchor="middle" font-family="'Baloo 2'" font-weight="700" font-size="${30 * k}" fill="#FFE7A0" stroke="#2A1008" stroke-width="${5 * k}" paint-order="stroke" letter-spacing="${2 * k}">Boss of Thunder Peak</text>`
    + bannerSvg(cx, top + 22 * k + ph / 2, pw, ph, 'Thunder Hawk', 50 * k, { col: '#FFF3D6', cords: false }), 30);
  const sx = cx - pw / 2 + 10 * k, sy = top + 22 * k + ph / 2;
  svg(ring(sx, sy, 92 * k, '#FFD678', 4 * k, .85) + ring(sx, sy, 130 * k, '#FFD678', 2.5 * k, .4) + glow(sx, sy, 140 * k, '#FFC850', .5), 31, { blend: 'screen' });
  seal('首領', sx, sy, 118 * k, -8, 32, { glowCol: 'rgba(255,200,90,.6)' });
}
/** Night turning to dawn (store screenshot 6 in a wide frame): the moon's arc to the sun with the offline cap on
    a banner, a sea of clouds, Lin Yue meditating while Spirit Stones, Qi and loot stream in. */
function sleepScene({ hx, base, h }) {
  const g = id('sk');
  svg(`<defs><linearGradient id="${g}" x1="0" y1="0" x2="${W}" y2="${H * .7}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#160F38"/><stop offset=".32" stop-color="#3E3070"/><stop offset=".58" stop-color="#9A6A9E"/><stop offset=".8" stop-color="#F09A82"/><stop offset="1" stop-color="#FFD08A"/></linearGradient></defs>
    <rect width="${W}" height="${H}" fill="url(#${g})"/>` + motes(70, 0, 0, W * .45, H * .6, 66, '#E8DFFF', '#FFFFFF', .5), 0);
  const mx = VERT ? 170 : 250, my = VERT ? 820 : 300, sx = VERT ? 910 : 1680, sy = VERT ? 1080 : 520;
  svg(glow(sx, sy, 640, '#FFD48A', .85) + `<circle cx="${sx}" cy="${sy}" r="118" fill="#FFF4CC"/>` + glow(sx, sy, 210, '#FFFFFF', .6)
    + glow(mx, my, 280, '#D8D0FF', .55) + `<mask id="cres"><rect width="${W}" height="${H}" fill="#fff"/><circle cx="${mx + 37}" cy="${my - 24}" r="74" fill="#000"/></mask><circle cx="${mx}" cy="${my}" r="80" fill="#F4F2FF" mask="url(#cres)"/>`, 1);
  const ridge = (seed, base0, amp, col, op) => { const r = rng(seed), ph = [r() * 6, r() * 6, r() * 6]; let d = `M-10 ${H + 10} L-10 ${base0}`;
    for (let x = -10; x <= W + 10; x += 12) d += ` L${x} ${(base0 - amp * (.5 * Math.abs(Math.sin(x * .0042 + ph[0])) + .32 * Math.abs(Math.sin(x * .011 + ph[1])) + .18 * Math.sin(x * .026 + ph[2]))).toFixed(1)}`;
    return `<path d="${d} L${W + 10} ${H + 10}Z" fill="${col}" opacity="${op}"/>`; };
  const rb = VERT ? 1150 : 640;
  svg(ridge(3, rb, 200, '#6A4A86', .5) + ridge(5, rb + 80, 170, '#5A3A70', .7) + ridge(8, rb + 160, 140, '#3E2650', .85), 2);
  const ax = (mx + sx) / 2, ay = Math.min(my, sy) - (VERT ? 380 : 330);
  svg(`<defs><filter id="arcb"><feGaussianBlur stdDeviation="8"/></filter></defs>
    <path d="M${mx} ${my} Q ${ax} ${ay} ${sx} ${sy}" fill="none" stroke="#FFC850" stroke-width="16" opacity=".35" filter="url(#arcb)"/>
    <path d="M${mx} ${my} Q ${ax} ${ay} ${sx} ${sy}" fill="none" stroke="#FFE7A0" stroke-width="7" stroke-dasharray="3 22" stroke-linecap="round"/>`
    + bannerSvg((mx + sx) / 2, VERT ? 690 : 96, 380, 82, 'Up to 8 h offline', 42), 3);
  const r = rng(61); let cl = '';
  const cy0 = VERT ? 1240 : 720;
  for (let i = 0; i < 50; i++) { const x = r() * (W + 120) - 60, y = cy0 + r() * (H - cy0), w = 170 + r() * 280; cl += `<ellipse cx="${x.toFixed(0)}" cy="${y.toFixed(0)}" rx="${w.toFixed(0)}" ry="${(w * .3).toFixed(0)}" fill="${r() > .5 ? '#FBE8E8' : '#E8CFE6'}" opacity="${(.55 + r() * .4).toFixed(2)}"/>`; }
  svg(`<defs><filter id="cb"><feGaussianBlur stdDeviation="7"/></filter></defs><g filter="url(#cb)">${cl}</g>`, 4);
  svg(glow(hx, base - h * .5, h * .78, '#FFD45A', .5) + rays(hx, base - h * .55, 24, 1100, '#FFE7A0', .26, 3), 10, { blend: 'screen' });
  const top = base - h;
  const icons = VERT
    ? [['hub/cur_stone', 790, top + 40, 130, -12, 1090, top - 200], ['hub/cur_stone', 900, top + 330, 104, 14, 1100, top + 120], ['items/techniques/res_qi', 210, top + 300, 120, 0, -20, top + 140],
      ['items/materials/ore_spirit_crystal', 280, top + 40, 112, -8, 40, top - 200], ['items/swords/jian_t2_spirit_steel', 900, top + 560, 130, 8, 1100, top + 720], ['hub/cur_stone', 160, top + 560, 92, -16, -30, top + 700]]
    : [['hub/cur_stone', hx + 420, top + 60, 130, -12, W + 30, top - 160], ['hub/cur_stone', hx + 560, top + 330, 104, 14, W + 40, top + 200], ['items/techniques/res_qi', hx - 470, top + 300, 120, 0, -40, top + 160],
      ['items/materials/ore_spirit_crystal', hx - 420, top + 40, 112, -8, 300, top - 260], ['items/swords/jian_t2_spirit_steel', hx + 640, top + 560, 130, 8, W + 40, top + 700], ['hub/cur_stone', hx - 620, top + 580, 92, -16, -40, top + 700],
      ['hub/cur_stone', hx + 250, top - 60, 70, 10, hx + 420, top - 330]];
  svg(icons.map(([, x, y, w, , sx0, sy0]) => { const gg = id('st'), mxp = (sx0 + x) / 2 + (y - sy0) * .18, myp = (sy0 + y) / 2 - (x - sx0) * .1;
    return `<defs><linearGradient id="${gg}" x1="${sx0}" y1="${sy0}" x2="${x}" y2="${y}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFC850" stop-opacity="0"/><stop offset=".6" stop-color="#FFC850" stop-opacity=".7"/><stop offset="1" stop-color="#FFF6C8" stop-opacity="1"/></linearGradient>
      <filter id="${gg}f"><feGaussianBlur stdDeviation="6"/></filter></defs>
      <path d="M${sx0} ${sy0} Q${mxp} ${myp} ${x} ${y}" fill="none" stroke="url(#${gg})" stroke-width="${w * .42}" stroke-linecap="round" filter="url(#${gg}f)"/>
      <path d="M${sx0} ${sy0} Q${mxp} ${myp} ${x} ${y}" fill="none" stroke="url(#${gg})" stroke-width="${w * .08}" stroke-linecap="round"/>`; }).join('')
    + motes(70, hx - 800, top - 100, hx + 800, base, 62), 33);
  put(CUT + 'f_meditate_cutout.png', { x: hx, y: base, h, z: 30, filter: lift('rgba(255,225,160,.55)') });
  icons.forEach(([p, x, y, w, rot]) => put(UI + p + '.svg', { x, y, w, ax: .5, ay: .5, rot, z: 35, filter: 'drop-shadow(0 0 20px rgba(255,220,120,.85)) drop-shadow(0 6px 6px rgba(20,8,4,.4))' }));
  svg(num('+52.6K', icons[0][1] + (VERT ? -80 : 30), icons[0][2] - 90, 70, '#FFFFFF', 0) + num('+1.2M Qi', icons[2][1] + (VERT ? 60 : -10), icons[2][2] - 100, 58, '#9AE8FF', 0), 70);
}
/** The end card: ink and gold, Lin Yue, icon B and the title stamping in with a gold ring, the tagline, the CTA
    plate and a neutral store-badge placeholder. cta: 'pre' (before launch) or 'play' (at launch). */
function endCard() {
  const play = Q.get('cta') === 'play';
  const g = id('ec');
  svg(`<defs><radialGradient id="${g}" cx="${VERT ? W / 2 : 1180}" cy="${VERT ? 520 : 330}" r="${Math.max(W, H) * .8}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#5A2A3A"/><stop offset=".4" stop-color="#2A1220"/><stop offset="1" stop-color="#0A0408"/></radialGradient></defs>
    <rect width="${W}" height="${H}" fill="url(#${g})"/>`, 0);
  const ix = VERT ? 560 : 1200, iy = VERT ? 330 : 250, is = VERT ? 280 : 250;
  svg(rays(ix, iy, 30, 1500, '#FFE7A0', .3, 41, .045) + glow(ix, iy, 700, '#FFC850', .4) + motes(80, 0, 0, W, H, 181, '#FFD45A', '#FFF6C8', .9), 1, { blend: 'screen' });
  // the ink wash rising at the bottom, and wisps across the top
  inkBottom(VERT ? 1500 : 930, { seed: 18, z: 2 });
  // Lin Yue
  if (VERT) put(HERO + 'f_stand_cutout.png', { x: 495, y: 1560, h: 820, z: 5, filter: lift('rgba(255,215,130,.5)') });
  else put(HERO + 'f_stand_cutout.png', { x: 390, y: 1130, h: 1060, z: 5, filter: lift('rgba(255,215,130,.5)') });
  // icon B with its gold ring
  svg(ring(ix, iy, is * .72, '#FFD678', 6, .9) + ring(ix, iy, is * .95, '#FFD678', 3, .45) + glow(ix, iy, is, '#FFC850', .6), 8, { blend: 'screen' });
  put(STORE + 'icon_512.png', { x: ix, y: iy, w: is, ax: .5, ay: .5, z: 9, filter: 'drop-shadow(0 0 0 #2A1008) drop-shadow(0 12px 16px rgba(0,0,0,.6))' });
  // title: the 修仙 seal stamped beside "Idle Cultivation"
  const ty = VERT ? 610 : 545, tcx = VERT ? 495 : 1310;
  const t = display('Idle Cultivation', tcx, ty, VERT ? 128 : 140, { face: 'gold', maxW: VERT ? 840 : 980 });
  svg(t.s, 12);
  const tw = measure('Idle Cultivation', t.fs);
  const sx = VERT ? 175 : tcx - tw / 2 - 150, sy = VERT ? iy : ty - t.fs * .32;
  svg(ring(sx, sy, VERT ? 110 : 120, '#FFD678', 4, .8) + glow(sx, sy, 140, '#FFC850', .45), 13, { blend: 'screen' });
  seal('修仙', sx, sy, VERT ? 150 : 150, -6, 14, { glowCol: 'rgba(255,190,90,.6)' });
  svg(display('BECOME THE STRONGEST AGAIN', VERT ? 495 : tcx - 40, ty + (VERT ? 104 : 112), VERT ? 54 : 58, { face: 'cream', maxW: VERT ? 840 : 1100, stroke: .22 }).s, 12);
  // CTA plate + badge
  const cy = VERT ? 1300 : 790;
  plate(play ? 'PLAY FREE NOW' : 'PRE-REGISTER NOW', '启程', VERT ? 495 : 1230, cy, VERT ? 840 : 860, { k: VERT ? .74 : .72, z: 20 });
  svg(badgePlaceholder(VERT ? 495 : 1230, cy + (VERT ? 150 : 165), VERT ? 520 : 460, VERT ? 120 : 108), 25);
  placeholder(['Store badge: neutral placeholder; use the official', 'Google Play badge art and its rules at export'], VERT ? { y: 1590, x: 70 } : { right: true, x: 36, y: 36 });
}

// ---- scene builders used by several panels ------------------------------------------------------
/** The Humble Hut yard, Lin Yue cross-legged in her mortal robe, jade Qi rings (F62 frame 4 look). */
function cultivateScene({ h, base, rings, pulse, hx, dusk = false }) {
  hut(5.0, -20, -1660, { dim: dusk ? .2 : 0 });
  if (dusk) svg(`<rect width="${W}" height="${H}" fill="#3A1A40" opacity=".28"/>`, 2);
  const cy = base - h * .42;
  svg(glow(hx, cy, h * .9, '#9AFFD8', .38) + rays(hx, cy, 22, 1100, '#C8FFF0', .22, 5), 10, { blend: 'screen' });
  svg(rings.map(([rx, ry, o]) => ringArc(hx, cy + 40, rx, ry, -3, 'back', '#9AFFD8', 6, o)).join(''), 12, { blend: 'screen' });
  put(HERO + 'f_mortal_meditate_cutout.png', { x: hx, y: base, h, z: 30, filter: lift('rgba(170,255,220,.45)', 'rgba(30,20,10,.5)') });
  svg(rings.map(([rx, ry, o]) => ringArc(hx, cy + 40, rx, ry, -3, 'front', '#9AFFD8', 6, o)).join('')
    + pulse.map(([r, o]) => ring(hx, cy, r, '#9AFFD8', 4, o, .9)).join('')
    + glow(hx, cy + h * .02, 80, '#E8FFF6', .9) + motes(50, hx - 700, 120, hx + 700, base, 71, '#9AFFD8', '#FFFFFF', .9), 40, { blend: 'screen' });
}
/** A tap: the finger's ring on the hero (where the player taps). */
function tapMark(x, y, k = 1) {
  svg(ring(x, y, 46 * k, '#FFFFFF', 4, .9) + ring(x, y, 80 * k, '#FFFFFF', 2.5, .45) + glow(x, y, 50 * k, '#FFFFFF', .7), 65, { blend: 'screen' });
}
/** Thunderstruck Summit under the heavenly tribulation; hero = 'mortal' (meditating) or 'core' (risen, Golden Core). */
function tribulation({ hero }) {
  ground('ground06_thunderstruck_summit', { s: 5.0, ox: -15, oy: -1720 });
  svg(`<rect width="${W}" height="${H}" fill="#1A0A2E" opacity="${hero === 'core' ? .3 : .42}"/>`, 1);
  const vx = 1290, vy = 120;
  svg(glow(vx, vy, 700, '#8A5AE8', .6, .4) + [700, 540, 400, 280, 170].map((rx, i) => `<ellipse cx="${vx}" cy="${vy}" rx="${rx}" ry="${rx * .2}" fill="none" stroke="${i % 2 ? '#C8A8FF' : '#7A4AE0'}" stroke-width="${9 - i}" opacity="${.35 + i * .1}" stroke-dasharray="${rx * .9} ${rx * .35}" transform="rotate(${i * 9 - 6} ${vx} ${vy})"/>`).join('')
    + glow(vx, vy, 160, '#FFF2B0', .9, .5), 5, { blend: 'screen' });
  if (hero === 'mortal') {
    svg(bolt(vx - 40, vy + 20, 1270, 560, 3, { jag: 70, w: 11 }) + bolt(vx - 300, vy, 260, 900, 5, { jag: 90, w: 8 }) + bolt(vx + 260, vy + 10, 1720, 860, 13, { jag: 90, w: 8, forks: 2 })
      + glow(1280, 600, 300, '#D9C8FF', .6), 9, { blend: 'screen' });
    put(HERO + 'f_mortal_meditate_cutout.png', { x: 1290, y: 880, h: 560, z: 30, filter: 'drop-shadow(0 0 16px rgba(220,200,255,.7)) drop-shadow(0 20px 26px rgba(0,0,0,.5))' });
    svg(bolt(vx + 10, vy + 40, 1292, 470, 8, { jag: 30, w: 13, forks: 2 }) + glow(1292, 520, 170, '#FFFFFF', .7) + motes(50, 300, 200, 1600, 900, 21, '#C8A8FF', '#FFFFFF'), 40, { blend: 'screen' });
  } else {
    svg(`<defs><linearGradient id="beam" x1="0" y1="${vy}" x2="0" y2="1000" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFF6C8" stop-opacity=".95"/><stop offset=".6" stop-color="#FFD45A" stop-opacity=".5"/><stop offset="1" stop-color="#FFB030" stop-opacity="0"/></linearGradient>
      <filter id="bb" x="-50%" y="-10%" width="200%" height="120%"><feGaussianBlur stdDeviation="22"/></filter></defs>
      <path d="M${vx - 90} ${vy} L${vx + 90} ${vy} L${vx + 380} 1000 L${vx - 380} 1000Z" fill="url(#beam)" filter="url(#bb)"/>
      <path d="M${vx - 24} ${vy} L${vx + 24} ${vy} L${vx + 110} 1000 L${vx - 110} 1000Z" fill="url(#beam)" filter="url(#bb)"/>` + rays(1290, 560, 30, 1300, '#FFE7A0', .3, 9) + glow(1290, 560, 620, '#FFC850', .5), 8, { blend: 'screen' });
    svg(bolt(vx - 200, vy + 20, 160, 900, 5, { jag: 80, w: 8 }) + bolt(vx + 220, vy + 20, 1780, 880, 13, { jag: 80, w: 8, forks: 2 }), 9, { blend: 'screen' });
    put(HERO + 'f_golden_core_cutout.png', { x: 1290, y: 1010, h: 820, z: 30, filter: lift('rgba(255,215,120,.6)') });
    // the mortal robe falling away as light: pale cloth flecks drifting off her
    svg(shards(1290, 640, 26, 520, 17, { size: .7, paper: 0 }) + glow(1285, 1010 - 820 * .63, 120, '#FFF2B0', .95) + glow(1285, 1010 - 820 * .63, 40, '#FFFFFF', .9)
      + motes(70, 200, 150, 1720, 900, 22), 40, { blend: 'screen' });
  }
}
/** The row of five realm seals along the top: the first `n` stamped, the n-th landing with its gold ring. */
function sealRow(n) {
  const realms = ['开脉', '凝气', '气海', '筑基', '金丹'];
  const big = n === 5;
  realms.forEach((hz, i) => {
    const x = 560 + i * 200 + (big && i === 4 ? 50 : 0), y = 150, s = (big && i === 4) ? 230 : 140, on = i < n, landing = i === n - 1;
    if (!on) { seal(hz, x, y, s, 0, 50, { ghost: true }); return; }
    if (landing) svg(ring(x, y + (big ? 30 : 0), s * .78, '#FFD678', 5, .85) + ring(x, y + (big ? 30 : 0), s * 1.1, '#FFD678', 3, .4) + glow(x, y, s * 1.2, '#FFC850', .55), 49, { blend: 'screen' });
    seal(hz, x, y + (big && i === 4 ? 30 : 0), s, i % 2 ? 6 : -6, 51, { glowCol: landing ? 'rgba(255,200,90,.85)' : 'rgba(255,200,90,.3)' });
  });
  // the thin gold thread that links them
  svg(`<path d="M480 150 H1440" stroke="#FFE7A0" stroke-width="3" opacity=".5" stroke-dasharray="2 14" stroke-linecap="round"/>`, 48);
}
/** The Hub's currency pill (hub/bar_currency + cur_stone) with a count, glowing as gains land. */
function counter(cx, cy, text, k = 1) {
  svg(glow(cx - 110 * k, cy, 70 * k, '#BFF0FF', .9), 38, { blend: 'screen' });
  pic(UI + 'hub/bar_currency.svg', { x: cx - 108 * k * 1.1, y: cy - 13 * k * 1.1 * 1.6, w: 216 * k * 1.1, h: 52 * k * 1.1, z: 39 });
  put(UI + 'hub/cur_stone.svg', { x: cx - 108 * k * 1.1, y: cy - 4, w: 64 * k, ax: .5, ay: .5, z: 40 });
  svg(`<text x="${cx + 12 * k}" y="${cy + 14 * k}" text-anchor="middle" font-family="'Baloo 2'" font-weight="800" font-size="${40 * k}" fill="#FFF3D6" stroke="#2A1008" stroke-width="${6 * k}" paint-order="stroke">${text}</text>`, 41);
}
