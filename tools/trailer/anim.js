// The animated trailer (tools/trailer/video.html): every storyboard panel as a function of time, the camera
// (push-ins, parallax, shake, sway, tilt), the transitions (ink wipe as in ui/kit/ink_wipe.dart, whip pans with
// directional motion blur, dissolves, the diagonal split) and the full-frame flashes, driven by timeline.js.
// Nothing runs on wall-clock time: renderAt(T) rebuilds the frame for time T from scratch, so every frame is
// deterministic. Built on lib.js (drawing kit) and panels16.js / panels916.js (the key frames' scene pieces);
// both framings (16:9 and ?v=916) are laid out here.
/* eslint-disable no-unused-vars */

// ---------------------------------------------------------------- easing and time
const EZ = {
  lin: (x) => clamp(x),
  io: (x) => { x = clamp(x); return x < .5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2; },
  out: (x) => { x = clamp(x); return 1 - Math.pow(1 - x, 3); },
  out5: (x) => { x = clamp(x); return 1 - Math.pow(1 - x, 5); },
  in: (x) => { x = clamp(x); return x * x * x; },
  in2: (x) => { x = clamp(x); return x * x; },
  sm: (x) => { x = clamp(x); return x * x * (3 - 2 * x); },
  back: (x) => { x = clamp(x); const c1 = 1.9, c3 = c1 + 1; return 1 + c3 * Math.pow(x - 1, 3) + c1 * Math.pow(x - 1, 2); },
};
const kk = (t, a, d) => clamp((t - a) / d);
const lerp = (a, b, x) => a + (b - a) * x;
const fr = (t) => Math.floor(t * FPS + 1e-6);
/** A smooth deterministic wobble (sum of sines), for sway, flicker and breathing. */
const wob = (t, s = 0) => .5 * Math.sin(t * 2.1 + s) + .3 * Math.sin(t * 3.7 + s * 1.7) + .2 * Math.sin(t * 6.3 + s * 2.9);

// ---------------------------------------------------------------- groups and the camera
/** A full-stage group at z in the current parent; layers drawn by fn go into it (transform, opacity, filter,
    clip apply to all of them). */
function grp(z, o, fn) {
  const d = el('div', 'L', z); d.style.width = W + 'px'; d.style.height = H + 'px'; d.style.transformOrigin = '0 0';
  if (o.tf) d.style.transform = o.tf; if (o.op != null && o.op !== 1) d.style.opacity = o.op;
  if (o.filter) d.style.filter = o.filter; if (o.clip) d.style.clipPath = o.clip; if (o.blend) d.style.mixBlendMode = o.blend;
  if (o.iso) d.style.isolation = 'isolate';
  const prev = CUR; CUR = d; try { if (fn) fn(d); } finally { CUR = prev; }
  return d;
}
/** Camera transform: scale s and rotation about (ox, oy), then a pan (x, y). */
function camTf({ s = 1, x = 0, y = 0, rot = 0, ox = W / 2, oy = H / 2 } = {}) {
  return `translate(${x.toFixed(2)}px,${y.toFixed(2)}px) translate(${ox}px,${oy}px) rotate(${rot.toFixed(3)}deg) scale(${s.toFixed(5)}) translate(${-ox}px,${-oy}px)`;
}
/** The camera seen by a layer at depth k (0 = infinitely far, 1 = the subject plane, >1 nearer). */
function depth(cam, k) { return { s: 1 + ((cam.s || 1) - 1) * k, x: (cam.x || 0) * k + (cam.sx || 0), y: (cam.y || 0) * k + (cam.sy || 0), rot: cam.rot || 0, ox: cam.ox, oy: cam.oy }; }
function layer(z, cam, k, fn, o = {}) { return grp(z, Object.assign({ tf: camTf(depth(cam, k)) }, o), fn); }
/** A shake: deterministic per-frame offsets of amplitude a (px), decaying over dur from t0. */
function shake(t, t0, dur, a, seed = 1) {
  if (t < t0 || t > t0 + dur) return { sx: 0, sy: 0 };
  const f = fr(t - t0), r = rng(seed * 1000 + f), k = a * (1 - (t - t0) / dur) ** .6;
  return { sx: (r() * 2 - 1) * k, sy: (r() * 2 - 1) * k };
}

// ---------------------------------------------------------------- animated pieces
/** The F71A stamp-in: scale 1.7 -> .94 -> 1.0, fading in over the first 280 ms. */
function stampK(ms) {
  if (ms < 0) return { s: 1.7, o: 0 };
  if (ms < 280) { const e = EZ.out(ms / 280); return { s: 1.7 - .76 * e, o: e }; }
  if (ms < 420) return { s: .94 + .06 * EZ.out((ms - 280) / 140), o: 1 };
  return { s: 1, o: 1 };
}
/** A kit seal stamping in at local time t0 (seconds), with the gold ring it sends out. */
function sealA(hz, x, y, s, rot, z, t, t0, opts = {}) {
  const ms = (t - t0) * 1000; if (ms < 0) return null;
  const k = stampK(ms), d = seal(hz, x, y, s, rot, z, opts);
  d.style.transform = `rotate(${rot}deg) scale(${k.s.toFixed(4)})`; d.style.opacity = k.o.toFixed(3);
  if (opts.ring !== false) ringBurst(x, y, s * .45, s * (opts.ringR || 1.25), t, t0 + .2, z - 1, opts.ringW || Math.max(3, s * .03));
  return d;
}
/** The gold ring a seal sends out (boss_intro.dart _Ring): radius grows, width and alpha fade, over 520 ms. */
function ringBurst(x, y, r0, r1, t, t0, z, w = 4, dur = .52, col = '#FFD678') {
  const k = (t - t0) / dur; if (k <= 0 || k >= 1) return;
  const e = 1 - (1 - k) ** 2;
  svg(ring(x, y, r0 + (r1 - r0) * e, col, w * (1 - k) + 1, .85 * (1 - k)), z, { blend: 'screen' });
}
/** A number popping up and rising (battle floats and tap floats). age = seconds since it spawned. */
function numPop(text, x, y, size, col, rot, age, { rise = 70, life = 1.0, z = 70, pop = 1.25 } = {}) {
  if (age < 0 || age > life) return;
  const sc = age < .1 ? lerp(.35, pop, EZ.out(age / .1)) : age < .22 ? lerp(pop, 1, EZ.sm((age - .1) / .12)) : 1;
  const op = age > life * .72 ? 1 - (age - life * .72) / (life * .28) : 1;
  const yy = y - rise * EZ.out(age / life);
  grp(z, { tf: `translate(${x}px,${yy}px) scale(${sc.toFixed(4)}) translate(${-x}px,${-y}px)`, op: clamp(op) }, () => svg(num(text, x, y, size, col, rot), 1));
}
/** Motes drifting with velocity (vx, vy) px/s inside a box (wrapping), twinkling. */
function motesA(n, x0, y0, x1, y1, seed, t, { vx = 0, vy = -40, col = '#FFD45A', core = '#FFF6C8', size = 1, tw = 1 } = {}) {
  const g = id('mo'), r = rng(seed); let s = `<defs><radialGradient id="${g}"><stop offset="0" stop-color="${core}"/><stop offset=".28" stop-color="${col}" stop-opacity=".9"/><stop offset="1" stop-color="${col}" stop-opacity="0"/></radialGradient></defs>`;
  const bw = x1 - x0, bh = y1 - y0;
  for (let i = 0; i < n; i++) {
    const rad = (3 + r() * r() * 12) * size, sp = .5 + r(), ph = r() * 6.28, bx = r(), by = r(), o0 = .45 + r() * .55;
    const x = x0 + (((bx * bw + vx * sp * t) % bw) + bw) % bw, y = y0 + (((by * bh + vy * sp * t) % bh) + bh) % bh;
    const o = o0 * (1 - tw * .35 * (1 + Math.sin(t * (2 + sp * 3) + ph)) / 2);
    s += `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="${(rad * 2.6).toFixed(1)}" fill="url(#${g})" opacity="${o.toFixed(2)}"/>`;
  }
  return s;
}
/** Cherry petals falling and turning across the frame. */
function petals(n, seed, t, { x0 = 0, y0 = -40, x1 = W, y1 = H, vx = -70, vy = 60, size = 1 } = {}) {
  const r = rng(seed); let s = '';
  const bw = x1 - x0, bh = y1 - y0;
  for (let i = 0; i < n; i++) {
    const sp = .6 + r() * .8, bx = r(), by = r(), ph = r() * 6.28, sc = (.7 + r() * .7) * size, spin = (r() - .5) * 220;
    const x = x0 + (((bx * bw + vx * sp * t + 30 * Math.sin(t * 1.3 + ph)) % bw) + bw) % bw, y = y0 + (((by * bh + vy * sp * t) % bh) + bh) % bh;
    const flip = Math.cos(t * 2.4 * sp + ph);
    s += `<g transform="translate(${x.toFixed(1)} ${y.toFixed(1)}) rotate(${(ph * 57 + spin * t).toFixed(1)}) scale(${(sc * (.35 + .65 * Math.abs(flip))).toFixed(3)} ${sc.toFixed(3)})">
      <path d="M0 -11 C7 -9 9 0 0 11 C-9 0 -7 -9 0 -11Z" fill="${flip > 0 ? '#FFD3DE' : '#F6AFC2'}" opacity=".92"/><path d="M0 -8 V7" stroke="#E68AA2" stroke-width="1" opacity=".6"/></g>`;
  }
  return s;
}
/** Vertical calligraphy brushed in glyph by glyph: prog[i] 0..1 for glyph i (a clip that grows down the
    glyph, a hot brush tip at its edge). horiz lays the glyphs out left to right instead. */
function calligraphyA(text, x, y, size, prog, { gap = .98, z = 80, horiz = false, pop = 0 } = {}) {
  const g = id('cg'); let s = `<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFBE0"/><stop offset=".45" stop-color="#FFE7A0"/><stop offset="1" stop-color="#E8B657"/></linearGradient>
    <filter id="${g}f" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${size * .12}"/></filter></defs>`;
  [...text].forEach((ch, i) => {
    const p = clamp(prog[i] || 0); if (p <= 0) return;
    const xx = horiz ? x + i * size * gap : x, yy = horiz ? y : y + i * size * gap;
    const clip = id('cc'), ch2 = size * 1.25 * EZ.io(p);
    s += `<defs><clipPath id="${clip}"><rect x="${xx - size}" y="${yy - size}" width="${size * 2}" height="${ch2}"/></clipPath></defs>
      <g clip-path="url(#${clip})"><text x="${xx}" y="${yy}" text-anchor="middle" font-family="'Ma Shan Zheng'" font-size="${size}" fill="#FFC850" opacity=".85" filter="url(#${g}f)">${ch}</text>
      <text x="${xx}" y="${yy}" text-anchor="middle" font-family="'Ma Shan Zheng'" font-size="${size}" fill="url(#${g})" stroke="#2A1008" stroke-width="${size * .07}" stroke-linejoin="round" paint-order="stroke">${ch}</text></g>`;
    if (p < 1) { const ty = yy - size + ch2; s += glow(xx + size * .05, ty, size * .4, '#FFE7A0', .9) + `<circle cx="${xx + size * .05}" cy="${ty}" r="${size * .07}" fill="#FFF6C8"/>`; }
  });
  if (pop > 0) s += glow(horiz ? x + (text.length - 1) * size * gap : x, horiz ? y - size * .3 : y + (text.length - 1) * size * gap - size * .3, size * 1.6, '#FFFFFF', .9 * pop);
  return svg(s, z);
}
/** A display line whose words land one by one (scale pop + rise): times[i] when word i lands. */
function wordsA(text, x, y, size, t, times, { face = 'gold', maxW = W - 160, z = 85, anchor = 'middle', stroke = .2 } = {}) {
  const fs = Math.min(size, Math.floor(size * maxW / measure(text, size)));
  const words = text.split(' '), sp = measure('a b', fs) - measure('ab', fs);
  const ws = words.map((w) => measure(w, fs)), total = ws.reduce((a, b) => a + b, 0) + sp * (words.length - 1);
  let cx = anchor === 'middle' ? x - total / 2 : x;
  words.forEach((w, i) => {
    const t0 = times[Math.min(i, times.length - 1)], age = t - t0, wx = cx; cx += ws[i] + sp;
    if (age < 0) return;
    const sc = age < .12 ? lerp(1.35, .96, EZ.out(age / .12)) : age < .24 ? lerp(.96, 1, EZ.sm((age - .12) / .12)) : 1;
    const op = clamp(age / .08), mx = wx + ws[i] / 2, my = y - fs * .35;
    grp(z, { tf: `translate(${mx}px,${my + 10 * (1 - EZ.out(age / .2))}px) scale(${sc.toFixed(4)}) translate(${-mx}px,${-my}px)`, op },
      () => svg(display(w, wx, y, fs, { face, maxW: 99999, anchor: 'start', stroke }).s, 1));
  });
  return fs;
}
/** A text layer easing in (fade, rise, de-blur). */
function textIn(z, p, fn, { dy = 26, blur = 8 } = {}) {
  if (p <= 0) return;
  const e = EZ.out(p);
  grp(z, { tf: `translate(0px,${(dy * (1 - e)).toFixed(2)}px)`, op: clamp(p * 1.4), filter: e < .98 ? `blur(${(blur * (1 - e)).toFixed(2)}px)` : '' }, fn);
}
/** The keyword plate sliding up into place with its seal stamping on. */
function plateA(key, hz, cx, cy, pw, t, tp, ts, { k = 1, z = 92 } = {}) {
  const p = EZ.out(kk(t, tp, .3)); if (p <= 0) return;
  let info;
  grp(z, { tf: `translate(0px,${(70 * k * (1 - p)).toFixed(2)}px)`, op: clamp(kk(t, tp, .18)) }, () => { info = plate(key, hz, cx, cy, pw, { k, z: 1, noSeal: true }); });
  if (info) sealA(hz, info.sx, info.sy, info.ss, info.rot, z + 4, t, ts, { glowCol: 'rgba(0,0,0,.45)', ringR: .95 });
}
/** The 9:16 top veil (panels916.js topVeil) at an opacity. */
function veilTop(h, op) { topVeil(h, op); }

// ---------------------------------------------------------------- the ink wipe (ui/kit/ink_wipe.dart)
/** p 0..1 covers (ink fills from the left up to a brush-lobed edge), 1..2 leaves (the ink passes on to the right).
    dir -1 mirrors it (right to left). band [y0, y1] confines it to a cloud-edged band (the boss entrance). */
function inkWipe(p, z, { dir = 1, band = null, alpha = 1 } = {}) {
  if (p <= 0 || p >= 2) return;
  const k = Math.max(W, H) / 844 * 1.6, feather = 70 * k, span = W + 2 * feather, amp = 26 * k;
  const lob = (y, sd) => amp * (.55 * Math.sin(y / k * .021 + sd) + .3 * Math.sin(y / k * .057 + sd * 2.3) + .15 * Math.sin(y / k * .13 + sd * 4.1));
  const edge = (x0, sd, fillLeft, shift = 0) => { const out = fillLeft ? -feather - 60 : W + feather + 60; let d = `M${out} -10`;
    for (let y = -10; y <= H + 10; y += 10) d += ` L${(x0 + shift + lob(y, sd)).toFixed(1)} ${y}`; return d + ` L${out} ${H + 10}Z`; };
  const g = id('iw'); let s = `<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#241219"/><stop offset="1" stop-color="#0E070B"/></linearGradient>
    <radialGradient id="${g}p" cx="${W / 2}" cy="${H * .45}" r="${Math.max(W, H) * .6}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#5A2A36" stop-opacity=".29"/><stop offset=".55" stop-color="#3A1A24" stop-opacity=".1"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient></defs>`;
  const r = rng(11); let hairs = '';
  for (let i = 0; i < 26; i++) { const y = r() * H, h = (1 + r() * 2.6) * k * .6, x0 = -40 + r() * W * .8, x1 = x0 + (140 + r() * 280) * k * .7, a = .05 + r() * .08;
    hairs += `<rect x="${x0.toFixed(0)}" y="${y.toFixed(0)}" width="${(x1 - x0).toFixed(0)}" height="${h.toFixed(1)}" fill="rgb(170,110,90)" opacity="${a.toFixed(3)}"/>`; }
  const dust = (e, a, behind) => { const rr = rng(23); let d = '';
    for (let i = 0; i < 46; i++) { const y = rr() * H, off = (6 + rr() * 50) * k * .6 * (behind ? -1 : 1), rad = (1.2 + rr() * 2.8) * k * .55;
      d += `<circle cx="${(e + lob(y, .4) + off).toFixed(1)}" cy="${y.toFixed(0)}" r="${rad.toFixed(1)}" fill="#FFD678" opacity="${(a * (.35 + rr() * .55)).toFixed(2)}"/>`; } return d; };
  let body;
  if (p <= 1) {
    const e = -feather + EZ.io(p) * span, ink = edge(e, .4, true), cid = id('ic');
    const rs = rng(5); let spl = '';
    for (let i = 0; i < 12; i++) { const y = rs() * H, d = (14 + rs() * 40) * k * .7, rad = (1 + rs() * 2.6) * k * .7; spl += `<circle cx="${(e + lob(y, .4) + d).toFixed(1)}" cy="${y.toFixed(0)}" r="${rad.toFixed(1)}" fill="rgb(16,8,12)" opacity="${(.75 * (1 - p * .6)).toFixed(2)}"/>`; }
    body = `<path d="${edge(e, 1.7, true, 30 * k)}" fill="rgb(40,22,28)" opacity=".45"/><path d="${edge(e, 1.7, true, 14 * k)}" fill="rgb(32,16,22)" opacity=".6"/>
      <defs><clipPath id="${cid}"><path d="${ink}"/></clipPath></defs><path d="${ink}" fill="url(#${g})"/><g clip-path="url(#${cid})"><rect width="${W}" height="${H}" fill="url(#${g}p)"/>${hairs}</g>${spl}${dust(e, 1, false)}`;
  } else {
    const q = EZ.io(p - 1), e = -feather + q * span, ink = edge(e, 2.9, false), cid = id('ic');
    body = `<path d="${edge(e, 2.9, false, -26 * k)}" fill="rgb(40,22,28)" opacity="${(.35 * (1 - q)).toFixed(3)}"/>
      <defs><clipPath id="${cid}"><path d="${ink}"/></clipPath></defs><path d="${ink}" fill="url(#${g})"/><g clip-path="url(#${cid})"><rect width="${W}" height="${H}" fill="url(#${g}p)"/>${hairs}</g>${dust(e - 10, 1 - q, true)}`;
  }
  body = s + body;
  if (dir < 0) body = `<g transform="translate(${W} 0) scale(-1 1)">${body}</g>`;
  if (band) { const m = id('bm');
    body = `<defs><mask id="${m}"><rect width="${W}" height="${H}" fill="#000"/><path d="${inkEdge(band[0], 3, 0, band[1] + 200, 30)}" fill="#fff"/><path d="${inkEdge(band[1], 5.1, 0, H + 400, 30)}" fill="#000"/></mask></defs><g mask="url(#${m})">${body}</g>`; }
  return svg(body, z, { opacity: alpha });
}

// ---------------------------------------------------------------- shared animated scenes
function pastSkyA(cx, cy, t, { burst = 1300 } = {}) {
  const g = id('ps');
  svg(`<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#3A1020"/><stop offset=".38" stop-color="#B8402A"/><stop offset=".68" stop-color="#F0A040"/><stop offset="1" stop-color="#FFE0A0"/></linearGradient></defs>
    <rect x="-200" y="-200" width="${W + 400}" height="${H + 400}" fill="url(#${g})"/>` + glow(cx, cy, Math.max(W, H) * .5, '#FFF8D0', .95), 0);
  grp(1, { tf: `translate(${cx}px,${cy}px) rotate(${(t * 3).toFixed(2)}deg) translate(${-cx}px,${-cy}px)`, op: .85 + .15 * wob(t * 2, 1) }, () => svg(rays(cx, cy, 30, Math.max(W, H) * 1.1, '#FFF2C0', .5, 3, .045), 1));
  put(UI + 'kit/rewards/burst_levelup.svg', { x: cx, y: cy, w: burst, ax: .5, ay: .5, z: 2, opacity: .55, blend: 'screen', rot: 8 + t * 8 });
}
function pastHeroA(x, y, h, t, { z = 30, aura = 1 } = {}) {
  const cy = y - h * .52, fl = aura * (.88 + .12 * wob(t * 3, 2));
  svg(glow(x, cy, h * .62, '#FFC850', .8 * fl, 1.35) + glow(x, cy - h * .05, h * .38, '#FFF6D0', .9 * fl, 1.25), z - 6, { blend: 'screen' });
  grp(z - 5, { tf: `translate(${x}px,${cy}px) rotate(${(-t * 4).toFixed(2)}deg) translate(${-x}px,${-cy}px)`, blend: 'screen' }, () => svg(rays(x, cy, 22, h * 1.1, '#FFE7A0', .35 * fl, 11, .07), 1));
  // flame tongues: each lick flickers and climbs on its own phase
  const r = rng(17); let s = '';
  for (let i = 0; i < 30; i++) { const a = -Math.PI / 2 + (r() - .5) * 2.6, rr = h * (.3 + r() * .14), ph = r() * 6.28, sp = 2 + r() * 3;
    const cyc = ((t * sp * .35 + ph) % 1 + 1) % 1, bx = x + Math.cos(a) * rr * .72, by = cy + Math.sin(a) * rr * 1.1 - cyc * h * .05, L = h * (.12 + r() * .2) * (.7 + .5 * Math.sin(cyc * Math.PI));
    s += `<path d="M${bx - 26} ${by + 20} Q${bx + (r() - .5) * 60} ${by - L * .5} ${bx + (r() - .5) * 30} ${by - L} Q${bx + 20} ${by - L * .4} ${bx + 26} ${by + 20}Z" fill="${r() > .5 ? '#FFD45A' : '#FFF2B0'}" opacity="${((.35 + r() * .4) * Math.sin(cyc * Math.PI)).toFixed(2)}"/>`; }
  const f = id('fla');
  svg(`<defs><filter id="${f}"><feGaussianBlur stdDeviation="${h * .012}"/></filter></defs><g filter="url(#${f})">${s}</g>`, z - 4, { blend: 'screen', opacity: aura });
  put(HERO + 'f_golden_core_cutout.png', { x, y, h, z, filter: 'sepia(.62) saturate(1.6) hue-rotate(-10deg) brightness(1.1) contrast(1.04) drop-shadow(0 0 10px rgba(255,240,190,.95)) drop-shadow(0 0 46px rgba(255,200,90,.75))' });
}
function betrayalSkyA(cx, cy, t) {
  const g = id('bs');
  svg(`<defs><radialGradient id="${g}" cx="${cx}" cy="${cy}" r="${Math.hypot(W, H) * .62}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#4A1A2E"/><stop offset=".55" stop-color="#140810"/><stop offset="1" stop-color="#050204"/></radialGradient></defs>
    <rect x="-200" y="-200" width="${W + 400}" height="${H + 400}" fill="url(#${g})"/>` + motesA(40, 0, 0, W, H, 33, t, { vy: -50, vx: 12, col: '#FF6A4A', core: '#FFD0C0', size: .6 }), 0);
}
function hutA(s, ox, oy, t, { blur = 0, dim = 0, rays = 1 } = {}) {
  const f = [blur > .05 ? `blur(${blur.toFixed(2)}px)` : '', dim ? `brightness(${1 - dim})` : ''].join(' ').trim();
  ground('ground00a_humble_hut', { s, ox, oy, z: 0, filter: f });
  svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="#281410" opacity=".22"/>`, 2);
  const g = id('hr'), br = rays * (.8 + .2 * wob(t * 1.3, 4));
  svg(`<defs><linearGradient id="${g}" x1="${W}" y1="0" x2="${W * .2}" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFF0C0" stop-opacity=".75"/><stop offset="1" stop-color="#FFF0C0" stop-opacity="0"/></linearGradient>
    <filter id="${g}b"><feGaussianBlur stdDeviation="18"/></filter></defs>
    <g filter="url(#${g}b)"><path d="M${W} ${-H * .1} L${W} ${H * .15} L${W * .25} ${H * 1.1} L${W * .12} ${H * 1.05}Z" fill="url(#${g})"/>
    <path d="M${W} ${H * .22} L${W} ${H * .32} L${W * .45} ${H * 1.1} L${W * .36} ${H * 1.1}Z" fill="url(#${g})" opacity=".8"/></g>`, 3, { blend: 'screen', opacity: br });
}

// ---------------------------------------------------------------- the shots
// Each shot: scene(lt, ev) draws the picture (camera, layers), ui(lt, ev) the text and plates over it.
const SH = {};

// P01 · HOOK A: the strongest under heaven, wide, on the peak above the fallen
SH.P01 = {
  cam(lt, ev) { const s = 1 + .06 * EZ.sm(lt / 1.5) + .07 * EZ.in(kk(lt, ev.punch, .22));
    return VERT ? { s, ox: 540, oy: 760, y: -10 * lt } : { s, ox: 960, oy: 330 }; },
  scene(lt, ev) {
    const cam = this.cam(lt, ev);
    if (!VERT) {
      layer(0, cam, .25, () => pastSkyA(960, 470, lt));
      layer(8, cam, .6, () => {
        fallenRidge(930, [['m02_swordsman.png', 330, 1010, 300, -78, false], ['m02_guard.png', 560, 1060, 280, 70, true], ['m02_zhao.png', 1430, 1040, 330, 76, true],
          ['m02_archer.png', 1650, 1070, 260, -72, false], ['m05_elder.png', 220, 1090, 250, 84, true]]);
        svg(`<path d="M690 1090 L760 960 Q820 905 900 900 L1030 896 Q1110 905 1160 960 L1250 1090Z" fill="#1A0810"/><path d="M760 960 Q820 905 900 900 L1030 896 Q1110 905 1160 960" fill="none" stroke="#FFB060" stroke-width="4" opacity=".6"/>`, 11);
      });
      layer(30, cam, 1, () => { pastHeroA(960, 930, 820, lt, { z: 30 }); swordOfLight(1235, 640 + 6 * Math.sin(lt * 2.2), 560, 24, 33); });
      layer(40, cam, 1.35, () => svg(motesA(60, 100, 0, 1820, 1000, 3, lt, { vy: -70, vx: 10, size: 1.1 }), 1, { blend: 'screen' }));
      vignette(.45);
    } else {
      layer(0, cam, .25, () => pastSkyA(540, 820, lt, { burst: 1700 }));
      layer(8, cam, .6, () => {
        fallenRidge(1700, [['m02_swordsman.png', 150, 1800, 280, -78, false], ['m02_guard.png', 360, 1880, 250, 70, true], ['m02_zhao.png', 780, 1850, 300, 76, true],
          ['m02_archer.png', 960, 1900, 240, -72, false], ['m05_elder.png', 70, 1910, 230, 84, true]]);
        svg(`<path d="M250 1930 L330 1760 Q400 1690 480 1685 L610 1680 Q690 1690 750 1760 L840 1930Z" fill="#1A0810"/><path d="M330 1760 Q400 1690 480 1685 L610 1680 Q690 1690 750 1760" fill="none" stroke="#FFB060" stroke-width="4" opacity=".6"/>`, 11);
      });
      layer(30, cam, 1, () => { pastHeroA(540, 1720, 1120, lt, { z: 30 }); swordOfLight(860, 1290 + 6 * Math.sin(lt * 2.2), 720, 22, 33); });
      layer(40, cam, 1.35, () => svg(motesA(60, 0, 300, W, 1900, 3, lt, { vy: -70, vx: 10, size: 1.1 }), 1, { blend: 'screen' }));
      vignette(.4);
    }
  },
  ui(lt, ev) {
    const pr = ev.brush.map(([a, b]) => kk(lt, a, b - a));
    if (!VERT) {
      calligraphyA('天下第一', 1700, 250, 168, pr);
      textIn(85, kk(lt, ev.sub, .45), () => subtitle('“Once, I stood above all under heaven…”', { y: 1010, size: 62 }));
    } else {
      veilTop(820, .62);
      calligraphyA('天下第一', 180, 300, 190, pr, { horiz: true, gap: 210 / 190, z: 86 });
      textIn(88, kk(lt, ev.sub, .45), () => svg(display('“Once, I stood above all', 495, 500, 70, { face: 'cream', maxW: 840 }).s + display('under heaven…”', 495, 590, 70, { face: 'cream', maxW: 840 }).s, 1));
    }
  },
};

// P02 · HOOK B: punch in on her face, the sword of light, 天下第一 completes
SH.P02 = {
  cam(lt) { const s = 1 + .07 * (1 - EZ.out(lt / .25)) + .02 * EZ.sm(lt / 1.5);
    return VERT ? { s, ox: 500, oy: 700, y: 70 * EZ.sm(lt / 1.5) - 30 } : { s, ox: 820, oy: 420, y: 90 * EZ.sm(lt / 1.5) - 40 }; },
  scene(lt, ev) {
    const cam = this.cam(lt);
    if (!VERT) {
      layer(0, cam, .3, () => pastSkyA(820, 380, lt + 1.5, { burst: 1800 }));
      layer(30, cam, 1, () => { pastHeroA(820, 1515, 1500, lt + 1.5, { z: 30 }); swordOfLight(1270, 1010 + 8 * Math.sin(lt * 2), 940, 21, 27); });
      layer(40, cam, 1.4, () => svg(motesA(80, 0, 0, W, H, 7, lt, { vy: -160, vx: 6, size: 1.4 }) + streaksA(40, 0, 0, W, H, 90, 160, '#FFF2C0', .35, 4, 3, lt, 900), 1, { blend: 'screen' }));
      vignette(.5);
    } else {
      layer(0, cam, .3, () => pastSkyA(540, 900, lt + 1.5, { burst: 1900 }));
      layer(30, cam, 1, () => { pastHeroA(500, 1900, 1480, lt + 1.5, { z: 30 }); swordOfLight(850, 1600 + 8 * Math.sin(lt * 2), 1150, 16, 27); });
      layer(40, cam, 1.4, () => svg(motesA(70, 0, 300, W, 1800, 7, lt, { vy: -160, vx: 6, size: 1.3 }) + streaksA(36, 0, 300, W, H, 90, 180, '#FFF2C0', .35, 4, 3, lt, 900), 1, { blend: 'screen' }));
    }
  },
  ui(lt, ev) {
    const pr = ev.brush.map(([a, b]) => kk(lt, a, b - a)), pop = lt >= ev.pop ? Math.max(0, 1 - (lt - ev.pop) / .3) : 0;
    if (!VERT) {
      calligraphyA('天下第一', 1680, 215, 172, pr, { pop });
      textIn(85, ev.sub < 0 ? 1 : kk(lt, ev.sub, .4), () => subtitle('“Once, I stood above all under heaven…”', { y: 1010, size: 62 }));
    } else {
      veilTop(820, .7);
      calligraphyA('天下第一', 180, 300, 190, pr, { horiz: true, gap: 210 / 190, z: 86, pop });
      textIn(88, ev.sub < 0 ? 1 : kk(lt, ev.sub, .4), () => svg(display('“Once, I stood above all', 495, 500, 70, { face: 'cream', maxW: 840 }).s + display('under heaven…”', 495, 590, 70, { face: 'cream', maxW: 840 }).s, 1));
    }
    if (lt >= ev.pop && lt < ev.pop + 1 / FPS + 1e-6) svg(`<rect width="${W}" height="${H}" fill="#FFFFFF" opacity=".4"/>`, 120);
  },
};
/** Streaks that travel along their direction over time (light raking down, qi pouring in). */
function streaksA(n, x0, y0, x1, y1, a, L, col, op, seed, w, t, speed) {
  const r = rng(seed); let s = '';
  const ca = Math.cos(a * Math.PI / 180), sa = Math.sin(a * Math.PI / 180), bw = x1 - x0, bh = y1 - y0;
  for (let i = 0; i < n; i++) { const sp = .6 + r() * .8, l = L * (.4 + r() * .8);
    const x = x0 + (((r() * bw + ca * speed * sp * t) % bw) + bw) % bw, y = y0 + (((r() * bh + sa * speed * sp * t) % bh) + bh) % bh;
    s += `<path d="M${x.toFixed(0)} ${y.toFixed(0)} l${(ca * l).toFixed(0)} ${(sa * l).toFixed(0)}" stroke-width="${(w * (.5 + r())).toFixed(1)}" opacity="${(op * (.3 + r() * .7)).toFixed(2)}"/>`; }
  return `<g stroke="${col}" stroke-linecap="round">${s}</g>`;
}

// P03 · BETRAYAL: the faceless shadow rises behind her, blade raised
SH.P03 = {
  scene(lt, ev) {
    const cam = VERT ? { s: 1 + .03 * lt, ox: 600, oy: 900 } : { s: 1 + .03 * lt, ox: 1050, oy: 500 };
    const rise = (VERT ? 120 : 70) * (1 - EZ.out(lt / .8)), eyes = EZ.out(kk(lt, ev.eyes, .1)) * (.85 + .15 * wob(lt * 5, 3)), dimH = EZ.sm(lt / 1.0);
    const glint = lt > ev.glint ? Math.max(0, Math.sin(Math.PI * clamp((lt - ev.glint) / .3))) : 0;
    layer(0, cam, .3, () => betrayalSkyA(VERT ? 540 : 900, VERT ? 700 : 360, lt));
    if (!VERT) {
      layer(15, cam, .85, () => { svg(glow(820, 420, 620, '#C21E10', .3 + .2 * eyes, 1.2), 1, { blend: 'screen' });
        grp(2, { tf: `translate(0px,${rise}px)` }, () => svg(betrayer(820, 1240, 1240, { hx: 905, hy: 150, bx: 1165, by: 390, eyes: Math.max(.02, eyes) }), 1)); });
      layer(24, cam, 1, () => {
        svg(glow(1230, 1090 - 900 * .52, 450, '#FFC850', .4 * (1 - .5 * dimH), 1.3), 1, { blend: 'screen' });
        put(HERO + 'f_golden_core_cutout.png', { x: 1230, y: 1090, h: 900, z: 6, filter: `sepia(.4) saturate(1.15) brightness(${(.9 - .16 * dimH).toFixed(3)}) contrast(1.06) drop-shadow(0 0 6px rgba(255,210,120,.85)) drop-shadow(0 0 30px rgba(255,170,80,.45))` });
        if (glint > 0) svg(glow(1150, 380 + rise, 60, '#FFFFFF', .95 * glint) + glow(1150, 380 + rise, 170, '#FF8A6A', .4 * glint) + star(1150, 380 + rise, 70 * glint, 1), 10, { blend: 'screen' });
      });
      layer(40, cam, 1.3, () => svg(motesA(30, 300, 0, 1800, 1000, 37, lt, { vy: -60, vx: 20, col: '#FF6A4A', core: '#FFD0C0', size: .7 }), 1, { blend: 'screen' }));
      vignette(.6);
    } else {
      layer(15, cam, .85, () => { svg(glow(420, 950, 620, '#C21E10', .3 + .2 * eyes, 1.2), 1, { blend: 'screen' });
        grp(2, { tf: `translate(0px,${rise}px)` }, () => svg(betrayer(400, 1940, 1450, { hx: 560, hy: 790, bx: 850, by: 1000, eyes: Math.max(.02, eyes) }), 1)); });
      layer(24, cam, 1, () => {
        svg(glow(680, 1880 - 1250 * .52, 560, '#FFC850', .4 * (1 - .5 * dimH), 1.3), 1, { blend: 'screen' });
        put(HERO + 'f_golden_core_cutout.png', { x: 680, y: 1880, h: 1250, z: 6, filter: `sepia(.4) saturate(1.15) brightness(${(.9 - .16 * dimH).toFixed(3)}) contrast(1.06) drop-shadow(0 0 6px rgba(255,210,120,.85)) drop-shadow(0 0 30px rgba(255,170,80,.45))` });
        if (glint > 0) svg(glow(835, 985 + rise, 60, '#FFFFFF', .95 * glint) + glow(835, 985 + rise, 170, '#FF8A6A', .4 * glint) + star(835, 985 + rise, 70 * glint, 1), 10, { blend: 'screen' });
      });
      layer(40, cam, 1.3, () => svg(motesA(30, 0, 400, W, 1900, 37, lt, { vy: -60, vx: 20, col: '#FF6A4A', core: '#FFD0C0', size: .7 }), 1, { blend: 'screen' }));
      vignette(.6);
    }
  },
  ui(lt, ev) { line2(lt, ev); },
};
function line2(lt, ev) {
  const p = ev.sub < 0 ? 1 : kk(lt, ev.sub, .35);
  if (!VERT) textIn(85, p, () => subtitle(['“…until the one I trusted most', 'struck from behind.”'], { y: 1015, size: 58 }));
  else { veilTop(760, .6); textIn(88, p, () => svg(display('“…until the one I', 495, 420, 74, { face: 'cream', maxW: 860 }).s + display('trusted most', 495, 510, 74, { face: 'cream', maxW: 860 }).s + display('struck from behind.”', 495, 600, 74, { face: 'cream', maxW: 860 }).s, 1)); }
}
/** A four-point star glint. */
function star(x, y, k, o = 1) {
  return `<path d="M${x} ${y - k} L${x + k * .1} ${y - k * .1} L${x + k} ${y} L${x + k * .1} ${y + k * .1} L${x} ${y + k} L${x - k * .1} ${y + k * .1} L${x - k} ${y} L${x - k * .1} ${y - k * .1}Z" fill="#FFFFFF" opacity="${o}"/>`;
}

// P04 · SHATTER: the blade lands, the screen cracks in vermilion, the soul breaks into shards
SH.P04 = {
  scene(lt) {
    const sh = lt < 4 / FPS ? shake(lt, 0, 4 / FPS + .001, 16, 4) : { sx: 0, sy: 0 };
    const cam = Object.assign({ s: 1.02 + .015 * EZ.sm(lt), ox: W / 2, oy: H / 2 }, sh);
    const ix = VERT ? 610 : 1185, iy = VERT ? 1010 : 610;
    layer(0, cam, .3, () => betrayalSkyA(VERT ? 540 : 900, VERT ? 700 : 360, lt + 1));
    layer(20, cam, .9, () => {
      if (!VERT) svg(betrayer(860, 1240, 1240, { hx: 1010, hy: 470, bx: 1250, by: 650, rim: .8 }), 1, { opacity: .8 });
      else svg(betrayer(440, 1940, 1450, { hx: 640, hy: 960, bx: 960, by: 1150, rim: .8 }), 1, { opacity: .8 });
    });
    layer(30, cam, 1, () => {
      if (!VERT) put(HERO + 'f_golden_core_cutout.png', { x: 1230, y: 1090, h: 900, z: 1, filter: 'brightness(.18) sepia(1) saturate(3) hue-rotate(-20deg) drop-shadow(0 0 8px rgba(255,200,80,.8)) drop-shadow(0 0 24px rgba(255,160,60,.5))' });
      else put(HERO + 'f_golden_core_cutout.png', { x: 680, y: 1880, h: 1250, z: 1, filter: 'brightness(.18) sepia(1) saturate(3) hue-rotate(-20deg) drop-shadow(0 0 8px rgba(255,200,80,.8)) drop-shadow(0 0 24px rgba(255,160,60,.5))' });
    });
    svg(`<rect width="${W}" height="${H}" fill="#C21E10" opacity="${(.32 - .12 * EZ.out(lt / .5)).toFixed(3)}"/>`, 32, { blend: 'screen' });
    const bl = 1 - .45 * EZ.out(lt / .6);
    layer(45, cam, 1.05, () => svg(glow(ix, iy, 420 + 200 * EZ.out(lt / .4), '#FFFFFF', .8 * bl) + glow(ix, iy, 140, '#FFFFFF', bl), 1, { blend: 'screen' }));
    layer(50, cam, 1.1, () => svg(shardsA(ix, iy, 46, VERT ? 1100 : 1000, 4, lt, { size: VERT ? 1.15 : 1, paper: .22 }), 1));
    grp(60, { tf: camTf(cam) }, () => svg(cracksA(ix, iy, 21, EZ.out(lt / .2), { n: 7, R: VERT ? 2000 : 1700, depth: 2, w: 1.1 }), 1));
    vignette(.65);
  },
  ui(lt, ev) { line2(lt, ev); },
};
/** cracks() drawn out to progress p (each segment's dash grows from the impact). */
function cracksA(cx, cy, seed, p, o) {
  if (p <= 0) return '';
  const s = cracks(cx, cy, seed, o);
  return s.replace(/<path d="/g, `<path pathLength="1" stroke-dasharray="1 1" stroke-dashoffset="${(1 - p).toFixed(4)}" d="`);
}
/** shards() in flight: positions eased out from the impact, trails long while they are fast, slow spin. */
function shardsA(cx, cy, n, R, seed, t, { size = 1, paper = .35 } = {}) {
  const r = rng(seed); let s = ''; const g = id('sh');
  s += `<defs><filter id="${g}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${4 * size}"/></filter></defs>`;
  const f = .12 + .88 * EZ.out5(t / .95), v = 1 - EZ.out(t / .7);
  for (let i = 0; i < n; i++) { const a = r() * Math.PI * 2, d0 = R * (.15 + r() * .95), d = d0 * f, x = cx + Math.cos(a) * d, y = cy + Math.sin(a) * d * .8 + 120 * t * t * r(), rot = r() * 360 + (r() - .5) * 400 * t, sc = size * (.6 + r() * 1.3);
    const tl = (40 + 220 * v) * sc;
    const trail = `<path d="M${x.toFixed(0)} ${y.toFixed(0)} L${(x - Math.cos(a) * tl).toFixed(0)} ${(y - Math.sin(a) * tl * .8).toFixed(0)}" stroke="#FFFFFF" stroke-width="${6 * sc}" stroke-linecap="round" opacity="${(.2 + .3 * v).toFixed(2)}" filter="url(#${g})"/>`;
    if (r() < paper) s += trail + `<g transform="translate(${x.toFixed(0)} ${y.toFixed(0)}) rotate(${rot.toFixed(0)}) scale(${(sc * 2.2).toFixed(2)})"><rect x="-9" y="-11" width="18" height="22" rx="2" fill="#FBF1DC" stroke="#5A2A16" stroke-width="1.5"/><path d="M-5 -5h10M-5 -1h10M-5 3h7" stroke="#B0281A" stroke-width="1.2"/></g>`;
    else s += trail + `<g transform="translate(${x.toFixed(0)} ${y.toFixed(0)}) rotate(${rot.toFixed(0)}) scale(${(sc * 2.4).toFixed(2)})"><path d="M0 -13 L9 -3 L4 13 L-8 5Z" fill="#FFFFFF" stroke="#FFE7A0" stroke-width=".8"/><path d="M0 -13 L9 -3 L1 1Z" fill="#E8F0FF"/></g>`; }
  return s;
}

// P05 · WAKING: morning in the hut yard, the weak body
SH.P05 = {
  cam(lt, ev) { const sw = { x: 1.6 * wob(lt * .9, 1), y: 1.2 * wob(lt * .8, 5) }, p = EZ.in2(kk(lt, ev.punch, .13));
    return VERT ? Object.assign({ s: 1 + .3 * p, ox: 600, oy: 980 }, sw) : Object.assign({ s: 1 + .3 * p, ox: 1216, oy: 462 }, sw); },
  scene(lt, ev) {
    const cam = this.cam(lt, ev), br = 1 + .006 * Math.sin(lt * 2.6);
    if (!VERT) {
      layer(0, cam, .9, () => hutA(5.6, -40, -1090, lt));
      layer(30, cam, 1, () => put(HERO + 'f_mortal_stand_cutout.png', { x: 1180, y: 1200, h: 1040, z: 1, scale: br, filter: 'saturate(.85) ' + lift('rgba(255,226,170,.4)', 'rgba(40,20,10,.45)') }));
      layer(40, cam, 1.2, () => svg(motesA(30, 500, 60, 1900, 900, 51, lt, { vy: -20, vx: -15, col: '#FFF0C0', core: '#FFFFFF', size: .7 }) + petals(18, 55, lt + 3), 1));
      vignette(.4);
    } else {
      layer(0, cam, .9, () => hutA(3.2, -60, -180, lt));
      layer(30, cam, 1, () => put(HERO + 'f_mortal_stand_cutout.png', { x: 560, y: 1900, h: 1360, z: 1, scale: br, filter: 'saturate(.85) ' + lift('rgba(255,226,170,.4)', 'rgba(40,20,10,.45)') }));
      layer(40, cam, 1.2, () => svg(motesA(30, 0, 300, W, 1600, 51, lt, { vy: -20, vx: -15, col: '#FFF0C0', core: '#FFFFFF', size: .7 }) + petals(16, 55, lt + 3, { y1: 1900 }), 1));
      vignette(.4);
    }
  },
  ui(lt, ev) {
    if (ev.sub == null) return;
    const p = kk(lt, ev.sub, .4);
    if (!VERT) textIn(85, p, () => subtitle('“This body… so weak.”', { y: 1010, size: 66 }));
    else { veilTop(700, .5); textIn(88, p, () => svg(display('“This body…', 495, 420, 92, { face: 'cream', maxW: 860 }).s + display('so weak.”', 495, 530, 92, { face: 'cream', maxW: 860 }).s, 1)); }
  },
};

// P06 · "BUT I REMEMBER EVERYTHING." punch in, rack focus, the glint on the drum hit
SH.P06 = {
  cam(lt) { const s = 1 + .1 * (1 - EZ.out(lt / .14)) + .04 * clamp(lt / 1.5);
    return VERT ? { s, ox: 640, oy: 1000 } : { s, ox: 900, oy: 400 }; },
  scene(lt) {
    const cam = this.cam(lt), blur = 7 * EZ.io(lt / .55), gl = lt < 0 ? 0 : lt < .1 ? EZ.out(lt / .1) * 1.25 : lt < .25 ? lerp(1.25, 1, (lt - .1) / .15) : Math.max(.35, 1 - (lt - .25) / .6);
    if (!VERT) {
      layer(0, cam, .7, () => hutA(7.2, -260, -1520, lt + 1, { blur, dim: .12 * EZ.sm(lt / .5) }));
      const x = 720, top = -70, h = 1448, w = 777;
      layer(20, cam, 1, () => {
        svg(glow(x + 140, 300, 520, '#FFE2AA', .45), 1, { blend: 'screen' });
        put(HERO + 'f_mortal_stand_cutout.png', { x, y: top + h, h, z: 10, filter: 'drop-shadow(0 0 10px rgba(255,226,170,.6)) drop-shadow(0 30px 40px rgba(30,14,8,.5))' });
        const ex = x - w / 2 + .79 * w, ey = top + .275 * h;
        if (gl > 0) svg(glow(ex, ey, 60 * gl, '#FFF6C8', .9) + `<g transform="translate(${ex} ${ey}) rotate(${(lt * 90).toFixed(1)}) scale(${gl.toFixed(3)})">${star(0, 0, 50, 1)}${star(0, 0, 22, 1).replace('<path', '<path transform="rotate(45)"')}</g>`, 20, { blend: 'screen' });
      });
      layer(40, cam, 1.3, () => svg(motesA(40, 900, 60, 1900, 900, 61, lt, { vy: -45, vx: -10, size: .9 }), 1, { blend: 'screen' }));
      vignette(.5);
    } else {
      layer(0, cam, .7, () => { ground('ground00a_humble_hut', { s: 3.2, ox: -60, oy: -180, filter: blur > .05 ? `blur(${blur.toFixed(2)}px) brightness(${(1 - .12 * EZ.sm(lt / .5)).toFixed(3)})` : '' });
        svg(`<rect x="-100" y="-100" width="${W + 200}" height="${H + 200}" fill="#281410" opacity=".22"/>`, 2); });
      const x = 540, h = 1448, w = 777, top = 600;
      layer(20, cam, 1, () => {
        svg(glow(x + 120, top + 380, 560, '#FFE2AA', .45), 1, { blend: 'screen' });
        put(HERO + 'f_mortal_stand_cutout.png', { x, y: top + h, h, z: 10, filter: 'drop-shadow(0 0 10px rgba(255,226,170,.6)) drop-shadow(0 30px 40px rgba(30,14,8,.5))' });
        const ex = x - w / 2 + .79 * w, ey = top + .275 * h;
        if (gl > 0) svg(glow(ex, ey, 60 * gl, '#FFF6C8', .9) + `<g transform="translate(${ex} ${ey}) rotate(${(lt * 90).toFixed(1)}) scale(${gl.toFixed(3)})">${star(0, 0, 50, 1)}${star(0, 0, 22, 1).replace('<path', '<path transform="rotate(45)"')}</g>`, 20, { blend: 'screen' });
      });
      layer(40, cam, 1.3, () => svg(motesA(40, 0, 200, W, 1500, 61, lt, { vy: -45, vx: -10, size: .9 }), 1, { blend: 'screen' }));
    }
  },
  ui(lt, ev) {
    const w = ev.words;
    if (!VERT) {
      wordsA('“But I remember', 1450, 470, 120, lt, [w[0], w[1], w[2]], { maxW: 860 });
      wordsA('everything.”', 1450, 610, 120, lt, [w[3]], { maxW: 860 });
    } else {
      veilTop(700, .55);
      wordsA('“But I remember', 495, 330, 118, lt, [w[0], w[1], w[2]], { maxW: 850, z: 88 });
      wordsA('everything.”', 495, 470, 118, lt, [w[3]], { maxW: 850, z: 88 });
    }
  },
};
