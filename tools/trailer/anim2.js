// The animated trailer, shots P07-P18 (cultivate, breakthrough, battle, boss, grow, end card). See anim.js.
/* eslint-disable no-unused-vars */

// ---------------------------------------------------------------- P07 / P08 · CULTIVATE
const CULT = {
  tapCol: { '+3': ['#C8FBFF', 70], '+31': ['#9AFFD8', 92], '+128': ['#9AFFD8', 104], '+1.2K': ['#FFD45A', 140], '+1.2K!': ['#FFD45A', 186] },
};
function cultivateA(lt, ev, { speed }) {
  const L = VERT ? { hx: 540, base: 1420, h: 820, gs: 3.2, gx: -84, gy: -222 } : { hx: 960, base: 905, h: 760, gs: 5.0, gx: -20, gy: -1660 };
  const { hx, base, h } = L, cy = base - h * .42;
  const tl = speed ? lt * 1.0 + .9 * lt * lt / 1.5 : lt; // the time-lapse runs faster as it goes
  const dusk = speed ? EZ.sm(lt / 1.5) : 0;
  const cam = speed ? { s: 1 + .1 * EZ.io(lt / 1.5), ox: hx, oy: cy } : { s: 1 + .015 * lt, ox: hx, oy: cy };
  layer(0, cam, .85, () => {
    hutA(L.gs, L.gx, L.gy, tl, { dim: .22 * dusk, rays: 1 - .6 * dusk });
    if (dusk > 0) svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="#3A1A40" opacity="${(.34 * dusk).toFixed(3)}"/>`, 4);
  });
  const stack = speed ? 1 + 2 * EZ.sm(kk(lt, .1, 1.0)) : 1;
  const sizes = [[h * .36, h * .075], [h * .53, h * .11], [h * .7, h * .145]];
  layer(10, cam, 1, () => {
    svg(glow(hx, cy, h * .9, '#9AFFD8', .3 + .1 * stack / 3 + .05 * Math.sin(tl * 4)), 1, { blend: 'screen' });
    grp(2, { tf: `translate(${hx}px,${cy}px) rotate(${(tl * 6).toFixed(2)}deg) translate(${-hx}px,${-cy}px)`, blend: 'screen' }, () => svg(rays(hx, cy, 22, h * 1.5, '#C8FFF0', .22 + .1 * dusk, 5), 1));
    const arcs = (half) => sizes.map(([rx, ry], i) => { const o = clamp(stack - i) * [.75, .65, .5][i]; if (o <= .01) return '';
      return ringArc(hx, cy + 40, rx * (1 + .02 * Math.sin(tl * 3 + i)), ry, -3 + 2.5 * Math.sin(tl * 1.6 + i * 2), half, '#9AFFD8', 6, o); }).join('');
    svg(arcs('back'), 3, { blend: 'screen' });
    put(HERO + 'f_mortal_meditate_cutout.png', { x: hx, y: base, h, z: 5, scale: 1 + .006 * Math.sin(tl * 2.4), filter: lift('rgba(170,255,220,.45)', 'rgba(30,20,10,.5)') });
    // pulses: a ring leaves the dantian every period (shorter as the time-lapse speeds up)
    const per = speed ? .55 - .3 * EZ.sm(lt / 1.5) : .6; let pul = '';
    const n0 = Math.floor(tl / per);
    for (let k = n0 - 3; k <= n0; k++) { const a = tl - k * per; if (a < 0 || a > 1.0) continue;
      const e = EZ.out(a / 1.0); pul += ring(hx, cy, h * (.1 + .65 * e), '#9AFFD8', 4 * (1 - e) + 1, .85 * (1 - e), .9); }
    svg(arcs('front') + pul + glow(hx, cy + h * .02, 80 + 15 * Math.sin(tl * 5), '#E8FFF6', .9)
      + motesA(50, hx - 800, 80, hx + 800, base + 60, 71, tl, { vy: -90, vx: 0, col: '#9AFFD8', core: '#FFFFFF', size: .9 }), 8, { blend: 'screen' });
    if (speed) svg(streaksA(70, -200, 0, W + 200, base - 60, 0, 240, '#BFFFEA', .45 * EZ.sm(lt / .4), 81, 3, lt, 1600), 9, { blend: 'screen' });
  });
  // taps: the finger's ring on her and the Qi number rising (the game's tap float)
  const r = rng(speed ? 808 : 707);
  ev.taps.forEach(([t0, txt]) => {
    const tx = hx + (r() - .5) * h * .34, ty = cy + (r() - .5) * h * .3, ny = cy - h * .25 - r() * h * .25;
    let nx = hx + (r() > .5 ? 1 : -1) * (h * .3 + r() * h * .3); if (VERT) nx = clamp(nx, 210, 870);
    const age = lt - t0; if (age < 0) return;
    if (age < .4) { const e = EZ.out(age / .4); svg(ring(tx, ty, 30 + 90 * e, '#FFFFFF', 4 * (1 - e) + 1, .9 * (1 - e)) + glow(tx, ty, 60, '#FFFFFF', .7 * (1 - e)), 65, { blend: 'screen' }); }
    const [col, size] = CULT.tapCol[txt]; const big = txt.startsWith('+1.2K');
    numPop(txt.replace('!', ''), nx, ny, VERT ? size * 1.05 : size, col, (r() - .5) * 10, age, { rise: big ? 90 : 70, life: big ? 1.3 : .95, pop: big ? 1.45 : 1.25 });
    if (txt === '+1.2K!' && age < .5) svg(glow(nx, ny - 60, 320, '#FFD45A', .7 * (1 - age / .5)), 64, { blend: 'screen' });
  });
}
function cultivateUi(lt, ev) {
  if (!VERT) { inkBottom(870, { seed: 7 }); plateA('CULTIVATE', '修炼', 960, 975, 780, lt, ev.plate, ev.seal, { k: .74 }); }
  else { veilTop(560, .6); plateA('CULTIVATE', '修炼', 495, 230, 820, lt, ev.plate, ev.seal, { k: .74 }); }
}
SH.P07 = { scene(lt, ev) { cultivateA(lt, ev, { speed: false }); }, ui: cultivateUi };
SH.P08 = { scene(lt, ev) { cultivateA(lt, ev, { speed: true }); }, ui: cultivateUi };

// ---------------------------------------------------------------- P09 / P10 · BREAK THROUGH
const REALMS = ['开脉', '凝气', '气海', '筑基', '金丹'];
function sealPos(i) {
  // the row is centred as a group over Lin Yue (16:9: 442..1477, 9:16: 123..958)
  if (!VERT) { const big = i === 4; return { x: 512 + i * 200 + (big ? 50 : 0), y: 150 + (big ? 30 : 0), s: big ? 230 : 140 }; }
  return i < 4 ? { x: 183 + i * 150, y: 460, s: 120 } : { x: 853, y: 470, s: 210 };
}
/** The realm seals: the first `done` already stamped, then the next ones stamp at times[]. */
function sealRowA(lt, done, times) {
  if (!VERT) svg(`<path d="M445 150 H1475" stroke="#FFE7A0" stroke-width="3" opacity=".5" stroke-dasharray="2 14" stroke-linecap="round"/>`, 48);
  REALMS.forEach((hz, i) => {
    const p = sealPos(i), rot = VERT ? (i % 2 ? 6 : -6) : (i % 2 ? 6 : -6);
    const t0 = i < done ? -99 : times[i - done];
    if (t0 == null || lt < t0) { seal(hz, p.x, p.y, p.s, 0, 50, { ghost: true }); return; }
    const fresh = lt - t0 < .9;
    if (fresh && i < 4) svg(glow(p.x, p.y, p.s * 1.2, '#FFC850', .55 * (1 - (lt - t0) / .9)), 49, { blend: 'screen' });
    if (i === 4) svg(ring(p.x, p.y, p.s * .78, '#FFD678', 5, .85 * clamp((lt - t0 - .2) / .3)) + ring(p.x, p.y, p.s * 1.1, '#FFD678', 3, .4 * clamp((lt - t0 - .3) / .3)) + glow(p.x, p.y, p.s * 1.2, '#FFC850', .55 * clamp((lt - t0) / .3)), 49, { blend: 'screen' });
    sealA(hz, p.x, p.y, p.s, rot, 51, lt, t0, { glowCol: fresh || i === 4 ? 'rgba(255,200,90,.85)' : 'rgba(255,200,90,.3)', ringR: i === 4 ? 1.6 : 1.3 });
  });
}
function strike(t, times, win = .2) { let best = null; times.forEach((s, i) => { const a = t - s; if (a >= 0 && a < win && (best == null || a < best.a)) best = { a, i }; }); return best; }
function tribulationA(lt, ev, hero) {
  const core = hero === 'core';
  const strikes = core ? [-.05, ...ev.stamps] : [...ev.stamps, ev.stamps[0] + .32, ev.stamps[1] + .3];
  const st = strike(lt, strikes, .22), on = st ? (st.a < 2 / FPS ? 1 : st.a < 3 / FPS ? .3 : Math.max(0, .8 - st.a * 3.6)) : 0;
  const shk = core && ev.stamps[1] != null ? shake(lt, ev.stamps[1], 6 / FPS, 16, 7) : { sx: 0, sy: 0 };
  const rise = core ? EZ.out(lt / .7) : 0;
  const cam = Object.assign(core ? { s: 1 + .05 * EZ.sm(lt / 1.5), ox: VERT ? 540 : 960, oy: VERT ? 1100 : 560, y: lerp(-50, 30, EZ.io(lt / .9)) } : { s: 1 + .02 * lt, ox: VERT ? 540 : 960, oy: VERT ? 1100 : 560 }, shk);
  const vx = VERT ? 540 : 960, vy = VERT ? 560 : 120;
  layer(0, cam, .6, () => {
    if (!VERT) {
      ground('ground06_thunderstruck_summit', { s: 5.0, ox: -15, oy: -1720 });
      // with Lin Yue centred, the ground's iron-sand basin (svg x 242-290) would stand alone at her right and tip
      // the frame: patch it with the summit's own floor and backdrop, the same art shifted right (a horizontal shift
      // keeps the slab's horizon on its line), feathered in by a mask
      const m = 'linear-gradient(90deg, transparent 810px, #000 845px, #000 1162px, transparent 1180px)'; // screen x 1125-1495
      const g = ground('ground06_thunderstruck_summit', { s: 5.0, ox: -15 + 330, oy: -1720 });
      Object.assign(g.style, { maskImage: m, webkitMaskImage: m });
    }
    else pic(BG + 'grounds/ground06_thunderstruck_summit.svg', { x: -170, y: -560, w: 390 * 3.2, h: 844 * 3.2, flip: true });
    svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="#1A0A2E" opacity="${core ? .3 : .42}"/>`, 1);
    const rs = VERT ? [600, 460, 330, 210] : [700, 540, 400, 280, 170];
    svg(glow(vx, vy, VERT ? 640 : 700, '#8A5AE8', .55 + .2 * on, .4) + rs.map((rx, i) => `<ellipse cx="${vx}" cy="${vy}" rx="${rx}" ry="${rx * .2}" fill="none" stroke="${i % 2 ? '#C8A8FF' : '#7A4AE0'}" stroke-width="${9 - i}" opacity="${.35 + i * .1}" stroke-dasharray="${rx * .9} ${rx * .35}" stroke-dashoffset="${(-lt * rx * (.5 + i * .15)).toFixed(1)}" transform="rotate(${i * 9 - 6} ${vx} ${vy})"/>`).join('')
      + glow(vx, vy, 160, '#FFF2B0', .9, .5), 5, { blend: 'screen' });
  });
  layer(8, cam, .85, () => {
    if (core) {
      const bi = .85 + .15 * Math.sin(lt * 7);
      svg(`<defs><linearGradient id="beamA" x1="0" y1="${vy}" x2="0" y2="${VERT ? 1750 : 1000}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFF6C8" stop-opacity=".95"/><stop offset=".6" stop-color="#FFD45A" stop-opacity=".5"/><stop offset="1" stop-color="#FFB030" stop-opacity="0"/></linearGradient>
        <filter id="bbA" x="-50%" y="-10%" width="200%" height="120%"><feGaussianBlur stdDeviation="22"/></filter></defs>
        <g opacity="${bi.toFixed(3)}"><path d="M${vx - 90} ${vy} L${vx + 90} ${vy} L${vx + 380} ${VERT ? 1750 : 1000} L${vx - 380} ${VERT ? 1750 : 1000}Z" fill="url(#beamA)" filter="url(#bbA)"/>
        <path d="M${vx - 24} ${vy} L${vx + 24} ${vy} L${vx + 110} ${VERT ? 1750 : 1000} L${vx - 110} ${VERT ? 1750 : 1000}Z" fill="url(#beamA)" filter="url(#bbA)"/></g>`
        + glow(vx, VERT ? 1100 : 560, 620, '#FFC850', .5), 1, { blend: 'screen' });
      grp(2, { tf: `translate(${vx}px,${VERT ? 1100 : 560}px) rotate(${(lt * 5).toFixed(2)}deg) translate(${-vx}px,${-(VERT ? 1100 : 560)}px)`, blend: 'screen' }, () => svg(rays(vx, VERT ? 1100 : 560, 30, 1300, '#FFE7A0', .3, 9), 1));
    }
    if (st) { // the strike: a fresh bolt (new shape each strike), plus side bolts
      const tx = VERT ? 540 : 960, ty = core ? (VERT ? 1000 : 520) : (VERT ? 1060 : 480);
      svg(bolt(vx + 10, vy + 40, tx + 2, ty, 8 + st.i * 17, { jag: 34, w: 13, forks: 2 }) + bolt(vx - 300, vy, VERT ? 60 : 260, VERT ? 1500 : 900, 5 + st.i * 11, { jag: 90, w: 8 })
        + bolt(vx + 260, vy + 10, VERT ? 1040 : 1720, VERT ? 1450 : 860, 13 + st.i * 7, { jag: 90, w: 8, forks: 2 }) + glow(tx, ty + 40, 300, '#D9C8FF', .6), 3, { blend: 'screen', opacity: on });
    } else if (!core) { // a faint far bolt between strikes keeps the sky alive
      const k = Math.floor(lt * 5), fl = (Math.sin(lt * 37) > .85) ? .5 : 0;
      if (fl) svg(bolt(vx + 300, vy, VERT ? 1000 : 1650, VERT ? 1100 : 700, 90 + k, { jag: 60, w: 5, forks: 1 }), 3, { blend: 'screen', opacity: fl });
    }
  });
  layer(30, cam, 1, () => {
    if (!core) {
      if (!VERT) put(HERO + 'f_mortal_meditate_cutout.png', { x: 960, y: 880, h: 560, z: 1, filter: `brightness(${(1 + .6 * on).toFixed(2)}) drop-shadow(0 0 16px rgba(220,200,255,.7)) drop-shadow(0 20px 26px rgba(0,0,0,.5))` });
      else put(HERO + 'f_mortal_meditate_cutout.png', { x: 540, y: 1480, h: 760, z: 1, filter: `brightness(${(1 + .6 * on).toFixed(2)}) drop-shadow(0 0 16px rgba(220,200,255,.7)) drop-shadow(0 20px 26px rgba(0,0,0,.5))` });
      svg(glow(VERT ? 540 : 962, VERT ? 1120 : 520, 170 + 60 * on, '#FFFFFF', .35 + .5 * on) + motesA(50, 300, 200, VERT ? 1080 : 1600, VERT ? 1700 : 900, 21, lt, { vy: -80, col: '#C8A8FF', core: '#FFFFFF' }), 3, { blend: 'screen' });
    } else {
      const hy = (VERT ? 1840 : 1010) + (VERT ? 160 : 130) * (1 - rise), hh = VERT ? 1100 : 820;
      put(HERO + 'f_golden_core_cutout.png', { x: vx, y: hy, h: hh, z: 1, filter: lift('rgba(255,215,120,.6)') });
      const cyh = hy - hh * .63;
      svg(flecks(vx, cyh, VERT ? 560 : 520, 29, lt) + glow(vx - 5, cyh, 120 + 20 * Math.sin(lt * 6), '#FFF2B0', .95) + glow(vx - 5, cyh, 40, '#FFFFFF', .9)
        + motesA(70, 100, 100, W - 100, H - 100, 22, lt, { vy: -110, size: 1 }), 3, { blend: 'screen' });
    }
  });
  if (on > .5 && st && st.a < 2 / FPS) svg(`<rect width="${W}" height="${H}" fill="#E8DDFF" opacity=".28"/>`, 70, { blend: 'screen' });
}
/** Pale flecks of the old mortal cloth burning off as light: they drift up and out, and fade. */
function flecks(cx, cy, R, seed, t) {
  const r = rng(seed); let s = '';
  for (let i = 0; i < 34; i++) { const a = r() * Math.PI * 2, d0 = R * (.2 + r() * .5), sp = 40 + r() * 120, ph = r(), life = 1.1 + r() * .6;
    const age = ((t + ph * life) % life), e = age / life, d = d0 + sp * age, x = cx + Math.cos(a) * d, y = cy + Math.sin(a) * d * .7 - 160 * age, sc = (.5 + r()) * (1 - e * .5);
    s += `<g transform="translate(${x.toFixed(1)} ${y.toFixed(1)}) rotate(${(r() * 360 + 200 * age).toFixed(0)}) scale(${(sc * 2.2).toFixed(2)})" opacity="${(Math.sin(e * Math.PI) * .95).toFixed(2)}"><path d="M0 -10 L7 -2 L3 10 L-6 4Z" fill="#FFFBEA" stroke="#FFE7A0" stroke-width=".8"/></g>`; }
  return s;
}
function btUi(lt, ev, done, times) {
  if (!VERT) { inkBottom(880, { seed: 9 }); plateA('BREAK THROUGH', '突破', 960, 980, 820, lt, ev.plate ?? -9, ev.seal ?? -9, { k: .74 }); }
  else { veilTop(700, .6); plateA('BREAK THROUGH', '突破', 495, 220, 860, lt, ev.plate ?? -9, ev.seal ?? -9, { k: .74, z: 92 }); }
  sealRowA(lt, done, times);
}
SH.P09 = { scene(lt, ev) { tribulationA(lt, ev, 'mortal'); }, ui(lt, ev) { btUi(lt, ev, 0, ev.stamps); } };
SH.P10 = { scene(lt, ev) { tribulationA(lt, ev, 'core'); }, ui(lt, ev) { btUi(lt, ev, 3, ev.stamps); } };

// ---------------------------------------------------------------- P11 / P12 · BATTLE
/** A battle stage with its three layers at parallax depths. */
function stageA(map, cam, { s, ox, oy }, drift) {
  ['far', 'mid', 'near'].forEach((l, i) => layer(i, cam, [.45, .7, 1][i], () => pic(BG + `battle/${map}_${l}.svg`, { x: ox - drift * [.3, .6, 1][i], y: oy, w: 780 * s, h: 560 * s, z: 1 })));
}
SH.P11 = {
  scene(lt, ev) {
    const imp = ev.fire.map((f) => f + .25), hs = 4 / FPS;
    const wt = lt - clamp(lt - imp[0], 0, hs) - clamp(lt - imp[2], 0, hs); // hit-stop on the first and the crit
    const cs = shake(lt, imp[2], .25, 10, 3);
    const cam = Object.assign({ s: 1.02 + .03 * EZ.sm(lt / 2), ox: W * .6, oy: H * .5 }, cs);
    const L = VERT ? { st: { s: 4.0, ox: -700, oy: -320 }, hero: [330, 1820, 1080], fox: [770, 1130, 520], boar: [880, 1600, 430], hand: [560, 1200], tgt: [770, 900] }
      : { st: { s: 2.56, ox: -40, oy: -260 }, hero: [470, 1090, 940], fox: [1530, 760, 430], boar: [1680, 1010, 380], hand: [760, 600], tgt: [1470, 560] };
    stageA('map01', cam, L.st, 18 * wt);
    svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="#06140E" opacity=".3"/>`, 4);
    // focus lines and a cool glow around the target on each hit
    const lastHit = imp.reduce((b, t) => (lt >= t && lt - t < .22 ? t : b), null);
    if (lastHit != null) { const a = (lt - lastHit) / .22; svg(speed(L.tgt[0], L.tgt[1], 120, 300, '#FFFFFF', .3 * (1 - a), 3 + Math.round(lastHit * 10)) + glow(L.tgt[0], L.tgt[1], 560, '#BFE6FF', .5 * (1 - a)), 5, { blend: 'screen' }); }
    layer(20, cam, 1, () => {
      // the fox: flinches on each hit, flashes, then goes down after the crit
      const kb = imp.reduce((s, t, i) => s + (lt >= t ? (i === 2 ? 70 : 30) * Math.exp(-(lt - t) / .14) : 0), 0);
      const fl = imp.reduce((s, t) => s + (lt >= t ? Math.exp(-(lt - t) / .05) : 0), 0);
      const dead = kk(lt, ev.death, .3);
      if (dead < 1) put(MON + 'm01_mistfox.png', { x: L.fox[0] + kb * (VERT ? .6 : 1), y: L.fox[1] - kb * (VERT ? .5 : 0) + 6 * Math.sin(wt * 3), h: L.fox[2], z: 1, scale: 1 - .1 * dead, opacity: 1 - dead,
        filter: `brightness(${(1 + .75 * Math.min(1, fl)).toFixed(2)}) ` + lift('rgba(200,230,255,.35)') });
      if (lt >= ev.death && lt - ev.death < .7) poof(L.fox[0], L.fox[1] - L.fox[2] * .45, lt - ev.death, 41, 1.1);
      const ch = EZ.io(kk(lt, ev.charge, .25)), bx = L.boar[0] - (VERT ? 20 : 40) * wt / 2 - (VERT ? 120 : 180) * ch;
      put(MON + 'm01_boar.png', { x: bx, y: L.boar[1] + (ch > 0 && ch < 1 ? -10 * Math.sin(ch * Math.PI * 3) : 0), h: L.boar[2], z: 2, filter: lift('rgba(255,240,200,.3)') });
    });
    layer(30, cam, 1, () => {
      const lean = ev.fire.reduce((s, f) => s + (lt >= f ? Math.exp(-(lt - f) / .15) : 0), 0);
      put(HERO + 'f_battle_empty_cutout.png', { x: L.hero[0] + 10 * Math.min(1, lean), y: L.hero[1] + 2 * Math.sin(wt * 2.2), h: L.hero[2], z: 1, rot: -1.5 * Math.min(1, lean), filter: lift('rgba(190,230,255,.45)') });
      // the volley: three swords, 0.25 s each, from her hand to the fox (recipe flying_sword)
      const offs = VERT ? [[0, 0, 0, 0], [-60, 80, 30, 60], [60, -70, -20, -50]] : [[0, -40, 0, -20], [-20, 60, 20, 40], [40, -150, -10, -60]];
      ev.fire.forEach((f, i) => {
        const q = (lt - f) / .25; if (q < 0) return;
        const [ax, ay, bx2, by2] = offs[i], sx = L.hand[0] + ax, sy = L.hand[1] + ay, ex = L.tgt[0] - 40 + bx2, ey = L.tgt[1] + by2;
        if (q < 1) {
          const e = EZ.in2(q) * .85 + q * .15, x = lerp(sx, ex, e), y = lerp(sy, ey, e) - Math.sin(e * Math.PI) * 50, ang = Math.atan2(ey - sy, ex - sx) * 180 / Math.PI;
          const tx = lerp(sx, ex, Math.max(0, e - .45)), ty = lerp(sy, ey, Math.max(0, e - .45));
          svg(`<path d="M${tx.toFixed(0)} ${ty.toFixed(0)} L${x.toFixed(0)} ${y.toFixed(0)}" stroke="#CFF0FF" stroke-width="${VERT ? 22 : 26}" stroke-linecap="round" opacity=".55"/>`, 2, { blend: 'screen', filter: 'blur(7px)' });
          put(VFX + 'vfx_flying_sword_proj.svg', { x, y, w: VERT ? 340 : 400, ax: .85, ay: .5, rot: ang, z: 3, filter: 'drop-shadow(0 0 22px rgba(200,235,255,.95))' });
        } else {
          const a = (lt - imp[i]); if (a < .35 && a >= 0) put(VFX + 'vfx_flying_sword_impact.svg', { x: ex + 30, y: ey, w: (VERT ? 300 : 330) * (.6 + .8 * EZ.out(a / .35)), ax: .5, ay: .5, z: 4, blend: 'screen', opacity: 1 - EZ.in2(a / .35) });
        }
      });
    });
    layer(40, cam, 1.25, () => svg(motesA(50, 0, 100, W, H, 31, wt, { vx: -40, vy: -30, col: '#CFF0FF', core: '#FFFFFF' }), 1, { blend: 'screen' }));
    const nums = VERT ? [['6,240', 900, 760, 84, '#FFFFFF', 4], ['5,980', 640, 700, 76, '#FFFFFF', -3], ['18.4K!', 700, 640, 150, '#FFD45A', -6]] : [['6,240', 1730, 600, 84, '#FFFFFF', 4], ['5,980', 1330, 420, 76, '#FFFFFF', -3], ['18.4K!', 1560, 330, 150, '#FFD45A', -6]];
    nums.forEach(([tx, x, y, sz, col, rot], i) => numPop(tx, x, y, sz, col, rot, lt - imp[i] - .03, { life: i === 2 ? 1.4 : 1.0, pop: i === 2 ? 1.5 : 1.25, rise: i === 2 ? 50 : 70 }));
  },
  ui(lt, ev) { battleUi(lt, ev); },
};
function battleUi(lt, ev) {
  if (!VERT) { inkBottom(900, { seed: 11 }); plateA('MASTER COMBAT ARTS', '战法', 960, 990, 900, lt, ev.plate ?? -9, ev.seal ?? -9, { k: .7 }); }
  else { veilTop(560, .6); plateA('MASTER COMBAT ARTS', '战法', 495, 220, 900, lt, ev.plate ?? -9, ev.seal ?? -9, { k: .66, z: 92 }); }
}
/** An enemy going down: a soft white poof with sparkles (enemy_death). */
function poof(x, y, a, seed, k = 1) {
  const r = rng(seed), e = EZ.out(a / .6); let s = '';
  for (let i = 0; i < 12; i++) { const an = r() * Math.PI * 2, d = (40 + r() * 120) * k * (.4 + .8 * e); s += `<circle cx="${(x + Math.cos(an) * d).toFixed(0)}" cy="${(y + Math.sin(an) * d * .8 - 30 * e).toFixed(0)}" r="${((40 + r() * 50) * k * (.6 + .6 * e)).toFixed(0)}" fill="#FFFFFF" opacity="${((.35 + r() * .35) * (1 - e)).toFixed(2)}"/>`; }
  const f = id('pf');
  svg(`<defs><filter id="${f}"><feGaussianBlur stdDeviation="10"/></filter></defs><g filter="url(#${f})">${s}</g>` + motesA(20, x - 150 * k, y - 150 * k, x + 150 * k, y + 120 * k, seed + 1, a, { vy: -120, col: '#FFFFFF', core: '#FFFFFF', size: 1.1 * (1 - e) }), 6);
}
SH.P12 = {
  scene(lt, ev) {
    const cam = { s: 1.02 + .03 * EZ.sm(lt / 2), ox: W * .6, oy: H * .5, x: -10 * lt };
    const L = VERT ? { st: { s: 4.0, ox: -900, oy: -320 }, crab: [640, 1560, 440], heron: [840, 1020, 400], hero: [300, 1840, 1050], cast: [520, 1150], ctr: [810, 470, 1.55], loot0: [840, 860] }
      : { st: { s: 2.56, ox: -60, oy: -270 }, crab: [1240, 900, 380], heron: [1690, 640, 360], hero: [440, 1090, 900], cast: [760, 560], ctr: [1660, 92, 1.9], loot0: [1690, 520] };
    stageA('map03', cam, L.st, 14 * lt);
    svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="#0A1030" opacity=".22"/>`, 4);
    layer(20, cam, 1, () => {
      // Vine Bind: the vines grow up around the crab in 8 frames, the crab strains against the Root
      const vg = kk(lt, ev.vine + .05, 8 / FPS), rooted = lt >= ev.root;
      put(MON + 'B3.png', { x: L.crab[0] + (rooted ? 3 * Math.sin(lt * 40) * Math.exp(-(lt - ev.root) / .6) : 0), y: L.crab[1], h: L.crab[2], z: 1, filter: `brightness(${rooted ? (1 + 1.5 * Math.exp(-(lt - ev.root) / .08)).toFixed(2) : 1}) ` + lift('rgba(200,255,200,.3)') });
      if (vg > 0) {
        const vw = VERT ? 660 : 620, top = L.crab[1] + 30 - vw * .9;
        grp(2, { clip: `inset(${((1 - EZ.out(vg)) * 100).toFixed(1)}% -20% 0 -20%)` }, () => put(VFX + 'vfx_vine_bind_ground.svg', { x: L.crab[0], y: L.crab[1] + 30, w: vw, z: 1, opacity: .95 }));
        const ia = lt - ev.root; if (ia >= -.05 && ia < .5) put(VFX + 'vfx_vine_bind_impact.svg', { x: L.crab[0], y: L.crab[1] - L.crab[2] * .37, w: (VERT ? 400 : 380) * (.7 + .5 * EZ.out((ia + .05) / .5)), ax: .5, ay: .5, z: 3, blend: 'screen', opacity: 1 - EZ.in2((ia + .05) / .55) });
      }
      // the heron: hit, then it goes down in a poof and drops its loot
      const ha = lt - ev.heron, gone = kk(lt, ev.heron + .12, .2);
      if (gone < 1) put(MON + 'm03_heron.png', { x: L.heron[0] + (ha > 0 ? 20 * Math.exp(-ha / .1) : 0), y: L.heron[1] + 8 * Math.sin(lt * 2.5), h: L.heron[2], z: 0, opacity: 1 - gone,
        filter: ha > 0 ? `brightness(${(1 + 2 * Math.exp(-ha / .07)).toFixed(2)}) saturate(${(1 - .6 * gone).toFixed(2)})` : '' });
      if (ha > .1 && ha < .8) poof(L.heron[0], L.heron[1] - L.heron[2] * .4, ha - .1, 12, 1);
    });
    layer(30, cam, 1, () => {
      const ca = lt - ev.vine;
      put(HERO + 'f_train_cutout.png', { x: L.hero[0], y: L.hero[1] + 2 * Math.sin(lt * 2.2), h: L.hero[2], z: 1, filter: lift('rgba(170,255,190,.45)') });
      svg(glow(L.cast[0], L.cast[1], 160 + (ca > 0 && ca < .5 ? 80 * (1 - ca / .5) : 0), '#9BE07C', .5 + (ca > 0 && ca < .5 ? .4 * (1 - ca / .5) : 0)), 2, { blend: 'screen' });
    });
    // the loot: Spirit Stones and the Earth saber burst out, hover, then fly on comet trails to the counter
    const [cx, cy, ck] = L.ctr, tgt = [cx - 108 * ck * 1.1, cy - 4];
    const loot = [['hub/cur_stone', 90, -10, -150, -190], ['hub/cur_stone', 74, 8, -260, -120], ['hub/cur_stone', 64, 14, 40, -260], ['saber', 140, -8, -280, 60]];
    let arrived = 0;
    loot.forEach(([p, w, rot, dx, dy], i) => {
      const t0 = ev.loot, ta = ev.arrive[i], a = lt - t0; if (a < 0) return;
      const hov = [L.loot0[0] + dx * (VERT ? .7 : 1), L.loot0[1] + dy * (VERT ? .7 : 1)];
      if (lt >= ta) { arrived++; return; }
      const fly0 = ta - .55; let x, y, sc = 1, trail = null;
      if (lt < fly0) { const e = EZ.out(a / .3); x = lerp(L.loot0[0], hov[0], e); y = lerp(L.loot0[1], hov[1], e) + 6 * Math.sin(lt * 6 + i); sc = .5 + .5 * e; }
      else { const q = EZ.in2((lt - fly0) / .55), mx = (hov[0] + tgt[0]) / 2 - 120, my = Math.min(hov[1], tgt[1]) - 60;
        const B = (u) => [(1 - u) ** 2 * hov[0] + 2 * (1 - u) * u * mx + u * u * tgt[0], (1 - u) ** 2 * hov[1] + 2 * (1 - u) * u * my + u * u * tgt[1]];
        [x, y] = B(q); sc = 1 - .45 * q; const pts = []; for (let k = 0; k <= 10; k++) pts.push(B(Math.max(0, q - .35 + .035 * k)));
        trail = pts; }
      if (trail) { const gid = id('lt'); svg(`<defs><linearGradient id="${gid}" x1="${trail[0][0]}" y1="${trail[0][1]}" x2="${x}" y2="${y}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#9AE8FF" stop-opacity="0"/><stop offset="1" stop-color="#E8FBFF" stop-opacity=".95"/></linearGradient></defs>
        <polyline points="${trail.map((pt) => pt[0].toFixed(0) + ',' + pt[1].toFixed(0)).join(' ')}" stroke="url(#${gid})" stroke-width="${w * .32}" fill="none" stroke-linecap="round" stroke-linejoin="round" style="filter:blur(3px)"/>`, 34, { blend: 'screen' }); }
      if (p === 'saber') {
        put(UI + 'kit/rarity/rarity_earth.svg', { x, y, w: w * 1.15 * sc, ax: .5, ay: .5, rot, z: 36, filter: 'drop-shadow(0 0 26px #3B7FE0) drop-shadow(0 8px 10px rgba(0,0,0,.5))' });
        put(UI + 'items/swords/saber_t2_moonlit.svg', { x, y: y - 2, w: w * sc, ax: .5, ay: .5, rot, z: 37 });
      } else put(UI + p + '.svg', { x, y, w: w * sc, ax: .5, ay: .5, rot: rot + 40 * a, z: 36, filter: 'drop-shadow(0 0 14px rgba(160,230,255,.9))' });
    });
    // the counter ticks up and glows as each gain lands
    const lastA = ev.arrive.filter((t) => lt >= t).pop(), g = lastA != null ? Math.exp(-(lt - lastA) / .18) : 0;
    const val = 47.9 + .3 * (arrived / loot.length);
    counterA(cx, cy, val.toFixed(1) + 'K', ck, g);
    if (lastA != null && lt - lastA < .35) ringBurst(tgt[0], tgt[1], 20, 90 * ck, lt, lastA, 42, 4, .35, '#E8FBFF');
    svg('', 1);
    numPop('Root', L.crab[0], L.crab[1] - L.crab[2] * .75, VERT ? 76 : 70, '#9BE07C', -4, lt - ev.root, { life: 1.4, rise: 40 });
    numPop('9,870', L.crab[0] - (VERT ? 120 : 180), L.crab[1] - L.crab[2] * .95, VERT ? 92 : 88, '#FFFFFF', -3, lt - ev.root - .06, { life: 1.1 });
    numPop('3,410', L.heron[0] + 40, L.heron[1] - L.heron[2] * .9, VERT ? 70 : 66, '#FFFFFF', 4, lt - ev.heron, { life: .9 });
  },
  ui(lt, ev) {
    battleUi(lt, ev);
    const a = lt - ev.strip; if (a < 0) return;
    const p = EZ.out(a / .25), sx = VERT ? 330 : 760, sy = VERT ? 440 : 60;
    grp(95, { tf: `translate(${(-40 * (1 - p)).toFixed(1)}px,0px)`, op: clamp(a / .15) }, () => { const d = strip('三', 'Zone cleared', sx, sy, VERT ? 2.0 : 2.1, 1); const sl = d.querySelector('.seal'); const k = stampK(a * 1000 - 60); sl.style.transform = `rotate(-8deg) scale(${k.s.toFixed(3)})`; sl.style.opacity = k.o; });
  },
};
/** The Hub currency pill with a count; glow g (0..1) as a gain lands. */
function counterA(cx, cy, text, k, g) {
  svg(glow(cx - 110 * k, cy, 70 * k * (1 + .5 * g), '#BFF0FF', .6 + .4 * g), 38, { blend: 'screen' });
  pic(UI + 'hub/bar_currency.svg', { x: cx - 108 * k * 1.1, y: cy - 13 * k * 1.1 * 1.6, w: 216 * k * 1.1, h: 52 * k * 1.1, z: 39 });
  put(UI + 'hub/cur_stone.svg', { x: cx - 108 * k * 1.1, y: cy - 4, w: 64 * k, ax: .5, ay: .5, z: 40, scale: 1 + .25 * g });
  svg(`<text x="${cx + 12 * k}" y="${cy + 14 * k}" text-anchor="middle" font-family="'Baloo 2'" font-weight="800" font-size="${40 * k}" fill="${g > .3 ? '#FFFFFF' : '#FFF3D6'}" stroke="#2A1008" stroke-width="${6 * k}" paint-order="stroke">${text}</text>`, 41);
}

// ---------------------------------------------------------------- P13 / P14 · BOSS (boss_intro.dart)
function bossA(tau, ev, lt0) {
  const at = ([a, d]) => kk(tau, a, d);
  const dim = at(ev.dim), band = at(ev.band), gl = EZ.sm(at(ev.glow)), rise = at(ev.rise), sil = EZ.sm(at(ev.sil)), col = EZ.sm(at(ev.col)), pl = EZ.out(at(ev.plate));
  const shk = shake(tau, ev.seal, 3 / FPS + .001, 12, 9);
  const cam = Object.assign({ s: 1 + .03 * EZ.sm(tau / 3), ox: W / 2, oy: H * .55 }, shk);
  const L = VERT ? { st: { s: 1920 / 560, ox: -900, oy: 0 }, band: [560, 1520], x: 470, y: 1330, h: 760, plate: [470, 1340, .95] }
    : { st: { s: 2.56, ox: -40, oy: -300 }, band: [150, 960], x: 960, y: 900, h: 760, plate: [960, 885, 1] };
  stageA('map06', cam, L.st, 6 * tau);
  svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="rgb(11,6,16)" opacity="${(.62 * dim).toFixed(3)}"/>`, 10);
  inkWipe(band, 12, { band: L.band, alpha: .94 });
  const { x, y, h } = L;
  if (gl > 0) svg(glow(x, y - h * .5, h * .62 * (1 + .05 * Math.sin(tau * 2.9)), '#F04A30', .7 * gl) + glow(x, y - h * .5, h * .3, '#C21E10', .4 * gl), 14, { blend: 'screen' });
  if (sil > 0) {
    const sc = 1.12 - .12 * EZ.out(rise), dy = 18 * (h / 290) * (1 - EZ.out(rise)), hov = col * 8 * Math.sin(tau * 2.4);
    put(MON + 'm06_hawk.png', { x, y: y + dy + hov, h, z: 15, scale: sc, opacity: sil * (1 - .6 * col), filter: 'brightness(0) sepia(1) saturate(30) hue-rotate(-12deg) brightness(.9) blur(9px)' });
    put(MON + 'm06_hawk.png', { x, y: y + dy + hov, h, z: 16, scale: sc, opacity: sil * (1 - col), filter: 'brightness(0) drop-shadow(0 0 4px #FF4A2A) drop-shadow(0 0 22px rgba(255,74,42,.85))' });
    if (col > 0) put(MON + 'm06_hawk.png', { x, y: y + dy + hov, h, z: 17, scale: sc, opacity: col, filter: 'drop-shadow(0 0 26px rgba(255,74,42,.55)) drop-shadow(0 0 60px rgba(140,190,255,.35))' });
    if (col > 0) svg(motesA(30, x - h * .6, y - h, x + h * .6, y, 141, tau, { vy: -60, col: '#BFE0FF', core: '#FFFFFF', size: .9 }), 18, { blend: 'screen', opacity: col });
    if (col > 0 && col < 1) svg(glow(x, y - h * .5, h * .7, '#FFFFFF', .35 * Math.sin(col * Math.PI)), 19, { blend: 'screen' });
  }
  // the name plate and the 首領 seal
  const [pcx, top, k] = L.plate;
  if (pl > 0) grp(30, { tf: `translate(0px,${(14 * k * (1 - pl)).toFixed(2)}px)`, op: pl }, () => {
    const pw = 500 * k, ph = 84 * k;
    svg(`<text x="${pcx}" y="${top + 6 * k}" text-anchor="middle" font-family="'Baloo 2'" font-weight="700" font-size="${30 * k}" fill="#FFE7A0" stroke="#2A1008" stroke-width="${5 * k}" paint-order="stroke" letter-spacing="${2 * k}">Boss of Thunder Peak</text>`
      + bannerSvg(pcx, top + 22 * k + ph / 2, pw, ph, 'Thunder Hawk', 50 * k, { col: '#FFF3D6', cords: false }), 1);
  });
  const sx = pcx - 250 * k + 10 * k, sy = top + 22 * k + 42 * k;
  if (tau >= ev.seal) svg(glow(sx, sy, 140 * k, '#FFC850', .5 * clamp((tau - ev.seal) / .3)), 31, { blend: 'screen' });
  ringBurst(sx, sy, 60 * k, 260 * k, tau, ev.seal + .15, 31, 6, .7);
  sealA('首領', sx, sy, 118 * k, -8, 32, tau, ev.seal, { glowCol: 'rgba(255,200,90,.6)', ringR: 1.5 });
}
function bossHead(tau, ev, op = 1) {
  if (op <= 0) return;
  const ts = [ev.head, ev.head + .1, ev.head + .2];
  grp(90, { op }, () => {
    if (!VERT) wordsA('DEFEAT LEGENDARY BOSSES', 960, 118, 104, tau, ts, { maxW: 1500, z: 1 });
    else { wordsA('DEFEAT LEGENDARY', 495, 300, 112, tau, ts.slice(0, 2), { maxW: 850, z: 1 }); wordsA('BOSSES', 495, 440, 140, tau, [ts[2]], { maxW: 850, z: 1 }); }
  });
}
SH.P13 = { scene(lt, ev) { bossA(lt, ev); }, ui(lt, ev) { if (VERT) veilTop(620, .5 * clamp((lt - ev.head + .3) / .3)); bossHead(lt, ev); } };
SH.P14 = SH.P13;

// ---------------------------------------------------------------- P15 · THE CLASH
SH.P15 = {
  scene(lt, ev) {
    const hit = ev.hit, a = lt - hit, pre = clamp(lt / hit), sk = shake(lt, hit, .4, 22, 15), s0 = shake(lt, 0, .12, 10, 16);
    const cam = Object.assign({ s: 1.04 + .03 * pre, rot: -4, ox: W / 2, oy: H / 2 }, { sx: sk.sx + s0.sx, sy: sk.sy + s0.sy });
    const L = VERT ? { st: { s: 4.0, ox: -1300, oy: -380 }, f: [580, 960], hero0: [250, 1880], hero1: [380, 1760], hh: 1050, hk0: [860, 900], hk1: [780, 1080], kh: 860 }
      : { st: { s: 2.56, ox: -40, oy: -300 }, f: [990, 470], hero0: [380, 1080], hero1: [600, 1040], hh: 900, hk0: [1640, 860], hk1: [1420, 960], kh: 900 };
    const q = a < 0 ? pre * pre * .3 + pre * .7 : 1; // slow approach, snapping at contact
    stageA('map06', cam, L.st, 30 * lt);
    svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="#1A1430" opacity=".38"/>`, 4);
    const [fx, fy] = L.f, flash = a >= 0 ? Math.exp(-a / .35) : 0;
    layer(6, cam, .9, () => svg(speed(fx, fy, 160, 260, '#FFFFFF', .25 + .3 * flash, 15) + glow(fx, fy, 900, '#D8E8FF', .35 + .4 * flash + .2 * pre), 1, { blend: 'screen' }));
    layer(20, cam, 1, () => {
      const hx = lerp(L.hk0[0], L.hk1[0], q) + (a > 0 ? 40 * (1 - Math.exp(-a / .2)) : 0), hy = lerp(L.hk0[1], L.hk1[1], q);
      put(MON + 'm06_hawk.png', { x: hx, y: hy, h: L.kh, rot: -14, z: 1, filter: `brightness(${(1 + 1.2 * flash).toFixed(2)}) drop-shadow(0 0 40px rgba(140,190,255,.7)) drop-shadow(0 30px 40px rgba(0,0,0,.5))` });
      svg(streaksA(40, hx - 100, hy - L.kh, hx + 600, hy, 200, 260, '#E8F0FF', .5 * (1 - flash * .5), 21, 4, lt, 500), 2, { blend: 'screen' });
    });
    layer(30, cam, 1, () => {
      const hx = lerp(L.hero0[0], L.hero1[0], q) - (a > 0 ? 30 * (1 - Math.exp(-a / .2)) : 0), hy = lerp(L.hero0[1], L.hero1[1], q);
      put(HERO + 'f_battle_empty_cutout.png', { x: hx, y: hy, h: L.hh, rot: -7, z: 1, filter: `brightness(${(1 + .8 * flash).toFixed(2)}) ` + lift('rgba(190,230,255,.6)') });
      svg(streaksA(40, hx - 700, hy - L.hh, hx, hy, 200, 240, '#E8F0FF', .5 * (1 - flash * .5), 23, 4, lt, 500), 2, { blend: 'screen' });
      if (a < .5) put(VFX + 'vfx_flying_sword_proj.svg', { x: lerp(hx + L.hh * .3, fx + 20, q), y: lerp(hy - L.hh * .55, fy + 10, q), w: VERT ? 380 : 420, ax: .85, ay: .5, rot: VERT ? -40 : -18, z: 3, opacity: a > 0 ? 1 - a / .5 : 1, filter: 'drop-shadow(0 0 26px rgba(220,240,255,1))' });
    });
    // the white flash: a star and a bloom that eats both silhouettes' edges, lightning forking off it
    const k0 = a < 0 ? 120 + 300 * pre * pre : 600 * (.35 + .65 * Math.exp(-a / .18));
    grp(50, { tf: camTf(cam), blend: 'screen' }, () => {
      svg(glow(fx, fy, a < 0 ? 200 + 300 * pre : 520 + 300 * EZ.out(a / .4), '#FFFFFF', a < 0 ? .4 + .5 * pre : .6 + .4 * flash) + glow(fx, fy, 220, '#FFFFFF', a < 0 ? .5 * pre : 1)
        + `<g transform="translate(${fx} ${fy}) scale(1.4 1) translate(${-fx} ${-fy})">${star(fx, fy, k0, a < 0 ? .6 * pre : .95)}</g>${star(fx, fy, k0 * .6, a < 0 ? .7 * pre : 1)}`
        + (a >= 0 ? ring(fx, fy, 260 + 700 * EZ.out(a / .6), '#FFFFFF', 6 * (1 - clamp(a / .6)) + 1, .8 * (1 - clamp(a / .6)), .55) : ''), 1);
      if (a >= 0 && a < .8) { const f2 = Math.floor(a * 15);
        svg(bolt(fx + (VERT ? 120 : 160), fy - (VERT ? 600 : 350), fx + 40, fy, 31 + f2, { jag: 50, w: 9, glowCol: '#7AAEFF', body: '#CFE2FF', forks: 2 }) + bolt(fx + (VERT ? 400 : 710), fy - (VERT ? 700 : 410), fx + 60, fy + 20, 37 + f2, { jag: 60, w: 7, glowCol: '#7AAEFF', body: '#CFE2FF', forks: 1 })
          + bolt(fx - 40, fy, fx - (VERT ? 300 : 500), fy + (VERT ? 500 : 380), 53 + f2, { jag: 50, w: 6, glowCol: '#7AAEFF', body: '#CFE2FF', forks: 1 }), 2, { opacity: Math.max(0, 1 - a / .8) * (f2 % 2 ? .7 : 1) });
      }
    });
    numPop('42.7K!', VERT ? 700 : 1480, VERT ? 720 : 240, 160, '#FFD45A', 7, a - .1, { life: 1.5, pop: 1.5, rise: 40 });
    vignette(.4);
  },
  ui(lt, ev) {
    const a = lt - ev.hit;
    const op = lt < ev.head ? 1 : 1 - kk(lt, ev.head, ev.hit - ev.head);
    if (op > 0) { if (VERT) veilTop(620, .5 * op); grp(90, { op }, () => {
      if (!VERT) svg(display('DEFEAT LEGENDARY BOSSES', 960, 118, 104, { face: 'gold', maxW: 1500 }).s, 1);
      else svg(display('DEFEAT LEGENDARY', 495, 300, 112, { face: 'gold', maxW: 850 }).s + display('BOSSES', 495, 440, 140, { face: 'gold', maxW: 850 }).s, 1); }); }
    if (a >= 0) { const w = a < 3 / FPS ? 1 : Math.max(0, 1 - (a - 3 / FPS) / .4) * .85; if (w > 0) svg(`<rect width="${W}" height="${H}" fill="#FFFFFF" opacity="${w.toFixed(3)}"/>`, 150); }
  },
};
