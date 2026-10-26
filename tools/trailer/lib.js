// Shared drawing kit for the trailer key frames (tools/trailer/panel.html). Ported from the store art
// (tools/store/scene.html: layers, cutouts, glows, rays, motes, bolts, focus lines, Qi rings, battle numbers,
// the kit seal, the RegionBanner plate) and extended with the trailer's own pieces: the brush-lobed ink band
// (ui/kit/ink_wipe.dart), the keyword plate with its stamped seal, subtitle and headline type, the gold ring a
// seal sends out (boss_intro.dart _Ring), the F71A strip, vermilion screen cracks and shards, the sword of
// light, the faceless betrayer, a neutral store-badge placeholder and the 9:16 safe-zone overlay.
// Everything is placed in stage pixels: 1920x1080 (16:9) or 1080x1920 (?v=916).
/* eslint-disable no-unused-vars */
const Q = new URLSearchParams(location.search);
const VERT = Q.get('v') === '916';
const W = VERT ? 1080 : 1920, H = VERT ? 1920 : 1080;
const CLEAN = !!Q.get('clean');
/** Shot progress 0..1 (the key frame's moment inside its shot); panels pick a default, render.js can step it. */
const T = Q.has('t') ? +Q.get('t') : null;
const ROOT = '../../';
const HERO = ROOT + 'art/masters/hero_official/', CUT = ROOT + 'tools/store/cutouts/', MON = ROOT + 'art/monsters/',
  BG = ROOT + 'art/bg/', VFX = ROOT + 'art/vfx/arts/', UI = ROOT + 'art/ui/', STORE = ROOT + 'store/play/';
const c = document.getElementById('c');
c.style.width = W + 'px'; c.style.height = H + 'px';
document.documentElement.style.width = document.body.style.width = W + 'px';
document.documentElement.style.height = document.body.style.height = H + 'px';
const waits = [];
/** The element new layers go into (anim.js groups layers for camera moves and parallax); null = the stage. */
let CUR = null;

function rng(seed) { return () => { seed |= 0; seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
const lobe = (x, s, a = 24) => a * (.55 * Math.sin(x * .0105 + s) + .3 * Math.sin(x * .029 + s * 2.3) + .15 * Math.sin(x * .067 + s * 4.1));
let uid = 0; const id = (p) => `${p}${++uid}`;
const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;');
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
function el(tag, cls, z) { const e = document.createElement(tag); if (cls) e.className = cls; if (z != null) e.style.zIndex = z; (CUR || c).appendChild(e); return e; }
/** A full-stage SVG layer at z (optional CSS blend mode / opacity / filter). */
function svg(html, z, { blend = '', opacity = 1, filter = '' } = {}) {
  const d = el('div', 'L', z); d.style.width = W + 'px'; d.style.height = H + 'px';
  if (blend) d.style.mixBlendMode = blend; d.style.opacity = opacity; if (filter) d.style.filter = filter;
  d.innerHTML = `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}">${html}</svg>`; return d;
}
function load(i) { waits.push(i.decode().catch(() => console.error('missing', i.src))); return i; }
/** A background picture at its display size (SVGs paint crisp at any size). */
function pic(src, { x = 0, y = 0, w, h, z = 0, flip = false, filter = '', opacity = 1, blend = '' }) {
  const i = load(Object.assign(new Image(), { src })); i.className = 'bgimg';
  Object.assign(i.style, { left: x + 'px', top: y + 'px', width: w + 'px', height: h + 'px', zIndex: z, filter, opacity, mixBlendMode: blend, transform: flip ? 'scaleX(-1)' : '' });
  (CUR || c).appendChild(i); return i;
}
/** A cutout or sprite anchored at (x, y) (ax, ay as fractions; default bottom centre), h or w its size. */
function put(src, { x, y, h, w, ax = .5, ay = 1, rot = 0, flip = false, z = 30, filter = '', opacity = 1, blend = '', scale = 1 }) {
  const i = load(Object.assign(new Image(), { src })); i.className = 'put';
  Object.assign(i.style, { left: x + 'px', top: y + 'px', zIndex: z, filter, opacity, mixBlendMode: blend, transformOrigin: `${ax * 100}% ${ay * 100}%`,
    transform: `translate(${-ax * 100}%, ${-ay * 100}%) rotate(${rot}deg) scale(${scale})${flip ? ' scaleX(-1)' : ''}` });
  if (h) i.style.height = h + 'px'; if (w) i.style.width = w + 'px';
  (CUR || c).appendChild(i); return i;
}
/** A battle stage (art/bg/battle/<map>_far|mid|near.svg, 780x560) scaled by s, its left edge at ox. */
function stage(map, { s = W / 780, ox = 0, oy = 0, z = 0, filter = '', layers = ['far', 'mid', 'near'], par = [0, 0, 0] } = {}) {
  layers.forEach((l, i) => pic(BG + `battle/${map}_${l}.svg`, { x: ox + par[i], y: oy, w: 780 * s, h: 560 * s, z: z + i, filter }));
}
/** A Cultivation Ground (art/bg/grounds/*.svg, 390x844) scaled by s with its top-left at (ox, oy). */
function ground(name, { s, ox = 0, oy = 0, z = 0, filter = '', opacity = 1 }) {
  return pic(BG + `grounds/${name}.svg`, { x: ox, y: oy, w: 390 * s, h: 844 * s, z, filter, opacity });
}
const glow = (cx, cy, r, col, op, sy = 1) => { const g = id('gl'); return `<defs><radialGradient id="${g}" cx="${cx}" cy="${cy / sy}" r="${r}" gradientUnits="userSpaceOnUse">
  <stop offset="0" stop-color="${col}" stop-opacity="${op}"/><stop offset=".42" stop-color="${col}" stop-opacity="${op * .42}"/><stop offset="1" stop-color="${col}" stop-opacity="0"/></radialGradient></defs>
  <ellipse cx="${cx}" cy="${cy / sy}" rx="${r}" ry="${r}" fill="url(#${g})" transform="scale(1 ${sy})"/>`; };
const rays = (cx, cy, n, R, col, op, seed = 1, wide = .05) => { const g = id('ry'), f = id('rb'), r = rng(seed); return `<defs><radialGradient id="${g}" cx="${cx}" cy="${cy}" r="${R}" gradientUnits="userSpaceOnUse">
  <stop offset=".04" stop-color="${col}" stop-opacity="${op}"/><stop offset=".5" stop-color="${col}" stop-opacity="${op * .35}"/><stop offset="1" stop-color="${col}" stop-opacity="0"/></radialGradient>
  <filter id="${f}" x="-10%" y="-10%" width="120%" height="120%"><feGaussianBlur stdDeviation="6"/></filter></defs>
  <g fill="url(#${g})" filter="url(#${f})">${Array.from({ length: n }, (_, i) => { const a = (i + r() * .6) / n * Math.PI * 2, w = wide * (.4 + r() * 1.1);
    return `<path d="M${cx} ${cy} L${cx + R * Math.cos(a - w)} ${cy + R * Math.sin(a - w)} L${cx + R * Math.cos(a + w)} ${cy + R * Math.sin(a + w)}Z"/>`; }).join('')}</g>`; };
function motes(n, x0, y0, x1, y1, seed, col = '#FFD45A', core = '#FFF6C8', size = 1) {
  const g = id('mo'), r = rng(seed); let s = `<defs><radialGradient id="${g}"><stop offset="0" stop-color="${core}"/><stop offset=".28" stop-color="${col}" stop-opacity=".9"/><stop offset="1" stop-color="${col}" stop-opacity="0"/></radialGradient></defs>`;
  for (let i = 0; i < n; i++) { const rad = (3 + r() * r() * 12) * size; s += `<circle cx="${(x0 + r() * (x1 - x0)).toFixed(0)}" cy="${(y0 + r() * (y1 - y0)).toFixed(0)}" r="${(rad * 2.6).toFixed(1)}" fill="url(#${g})" opacity="${(.45 + r() * .55).toFixed(2)}"/>`; }
  return s;
}
function bolt(x1, y1, x2, y2, seed, { jag = 60, steps = 14, glowCol = '#A87CFF', body = '#D9C8FF', core = '#FFFFFF', w = 10, forks = 3 } = {}) {
  const r = rng(seed);
  const path = (ax, ay, bx, by, n, j) => { let d = `M${ax.toFixed(1)} ${ay.toFixed(1)}`; const pts = [[ax, ay]];
    const dx = bx - ax, dy = by - ay, len = Math.hypot(dx, dy), nx = -dy / len, ny = dx / len;
    for (let i = 1; i < n; i++) { const t = i / n, o = (r() - .5) * 2 * j * Math.sin(t * Math.PI) ** .5; const px = ax + dx * t + nx * o, py = ay + dy * t + ny * o; pts.push([px, py]); d += ` L${px.toFixed(1)} ${py.toFixed(1)}`; }
    d += ` L${bx} ${by}`; pts.push([bx, by]); return { d, pts }; };
  const main = path(x1, y1, x2, y2, steps, jag); const ds = [[main.d, w]];
  for (let k = 0; k < forks; k++) { const p = main.pts[2 + Math.floor(r() * (main.pts.length - 5))]; const a = Math.atan2(y2 - y1, x2 - x1) + (r() > .5 ? 1 : -1) * (.4 + r() * .6), L = 120 + r() * 220;
    ds.push([path(p[0], p[1], p[0] + Math.cos(a) * L, p[1] + Math.sin(a) * L, 6, jag * .45).d, w * .5]); }
  const f1 = id('bf'), f2 = id('bf');
  return `<defs><filter id="${f1}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${w * 1.8}"/></filter>
    <filter id="${f2}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${w * .45}"/></filter></defs>
    <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    ${ds.map(([d, ww]) => `<path d="${d}" stroke="${glowCol}" stroke-width="${ww * 4}" opacity=".75" filter="url(#${f1})"/>`).join('')}
    ${ds.map(([d, ww]) => `<path d="${d}" stroke="${body}" stroke-width="${ww * 1.5}" filter="url(#${f2})"/>`).join('')}
    ${ds.map(([d, ww]) => `<path d="${d}" stroke="${core}" stroke-width="${ww * .55}"/>`).join('')}</g>`;
}
/** Anime focus lines around (cx, cy). */
function speed(cx, cy, n, r0, col, op, seed, R1 = 2400) { const r = rng(seed); let s = '';
  for (let i = 0; i < n; i++) { const a = r() * Math.PI * 2, w = .004 + r() * .01, R0 = r0 * (.8 + r() * .6);
    s += `<path d="M${cx + R0 * Math.cos(a)} ${cy + R0 * Math.sin(a)} L${cx + R1 * Math.cos(a - w)} ${cy + R1 * Math.sin(a - w)} L${cx + R1 * Math.cos(a + w)} ${cy + R1 * Math.sin(a + w)}Z" opacity="${(op * (.4 + r() * .6)).toFixed(2)}"/>`; }
  return `<g fill="${col}">${s}</g>`; }
/** Parallel motion streaks at angle a (degrees), for a whip pan or a dive. */
function streaks(n, x0, y0, x1, y1, a, L, col, op, seed, w = 3) { const r = rng(seed); let s = '';
  const ca = Math.cos(a * Math.PI / 180), sa = Math.sin(a * Math.PI / 180);
  for (let i = 0; i < n; i++) { const x = x0 + r() * (x1 - x0), y = y0 + r() * (y1 - y0), l = L * (.4 + r() * .8);
    s += `<path d="M${x.toFixed(0)} ${y.toFixed(0)} l${(ca * l).toFixed(0)} ${(sa * l).toFixed(0)}" stroke-width="${(w * (.5 + r())).toFixed(1)}" opacity="${(op * (.3 + r() * .7)).toFixed(2)}"/>`; }
  return `<g stroke="${col}" stroke-linecap="round">${s}</g>`; }
/** One half of a tilted ellipse ring ('back' = upper arc, 'front' = lower arc). */
function ringArc(cx, cy, rx, ry, tilt, half, col, w, op) {
  const sweep = half === 'back' ? 1 : 0, f = id('rf');
  const d = `M${cx - rx} ${cy} A${rx} ${ry} 0 0 ${sweep} ${cx + rx} ${cy}`;
  return `<defs><filter id="${f}" x="-20%" y="-50%" width="140%" height="200%"><feGaussianBlur stdDeviation="${w * 1.6}"/></filter></defs>
    <g transform="rotate(${tilt} ${cx} ${cy})" fill="none" stroke-linecap="round"><path d="${d}" stroke="${col}" stroke-width="${w * 4}" opacity="${op * .55}" filter="url(#${f})"/>
    <path d="${d}" stroke="${col}" stroke-width="${w}" opacity="${op}"/><path d="${d}" stroke="#FFFBE6" stroke-width="${w * .35}" opacity="${op}"/></g>`;
}
/** A full glowing circle ring (the qi pulse / the seal's gold ring). */
function ring(cx, cy, r, col, w, op, sy = 1) { const f = id('rg');
  return `<defs><filter id="${f}" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="${w * 1.5}"/></filter></defs>
  <g fill="none" transform="translate(${cx} ${cy}) scale(1 ${sy})"><circle r="${r}" stroke="${col}" stroke-width="${w * 3.5}" opacity="${op * .5}" filter="url(#${f})"/>
  <circle r="${r}" stroke="${col}" stroke-width="${w}" opacity="${op}"/><circle r="${r}" stroke="#FFFBE6" stroke-width="${w * .35}" opacity="${op}"/></g>`; }
/** Battle-style numbers (battle_game.dart _Float: Baloo 2 800, rosewood stroke). */
function num(text, x, y, size, col, rot = 0) {
  return `<g transform="translate(${x} ${y}) rotate(${rot})"><text text-anchor="middle" font-family="'Baloo 2'" font-weight="800" font-size="${size}"
    fill="rgba(10,4,6,.6)" stroke="rgba(10,4,6,.6)" stroke-width="${size * .2}" stroke-linejoin="round" y="${size * .07}">${esc(text)}</text>
    <text text-anchor="middle" font-family="'Baloo 2'" font-weight="800" font-size="${size}" fill="${col}" stroke="#2A1008" stroke-width="${size * .16}" stroke-linejoin="round" paint-order="stroke">${esc(text)}</text></g>`;
}
function dmg(text, x, y, size, col, rot = 0, z = 70) { return svg(num(text, x, y, size, col, rot), z); }
/** The kit seal (two hanzi stack). */
function seal(hz, x, y, s, rot, z, { glowCol = '', dim = false, ghost = false } = {}) {
  const d = el('div', 'seal' + (ghost ? ' ghost' : ''), z); const two = hz.length > 1;
  Object.assign(d.style, { left: x - s / 2 + 'px', top: y - s / 2 + 'px', width: s + 'px', height: s + 'px', fontSize: s * (two ? .4 : .66) + 'px', lineHeight: .95,
    borderWidth: Math.max(3, s * .035) + 'px', transform: `rotate(${rot}deg)`, paddingTop: s * .03 + 'px',
    boxShadow: `0 0 0 ${Math.max(3, s * .025)}px #2A1008, 0 ${s * .05}px 0 rgba(10,4,6,.6)${glowCol ? `, 0 0 ${s * .45}px ${s * .1}px ${glowCol}` : ''}`,
    filter: dim ? 'saturate(.6) brightness(.8)' : '' });
  d.innerHTML = two ? hz[0] + '<br>' + hz[1] : hz; return d;
}
/** The RegionBanner plate (kit/map/banner_region.svg) at size, with display text. */
function bannerSvg(cx, cy, w, h, text, fs, { col = '#FFF3D6', cords = true } = {}) {
  const g = id('bw'), r = id('br'); return `<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8A4A22"/><stop offset=".18" stop-color="#6A3414"/><stop offset=".34" stop-color="#7A3E1A"/><stop offset=".55" stop-color="#4E2410"/><stop offset=".72" stop-color="#5A2A12"/><stop offset="1" stop-color="#2A1008"/></linearGradient>
  <linearGradient id="${r}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF6C8"/><stop offset=".35" stop-color="#FFD45A"/><stop offset="1" stop-color="#B8812A"/></linearGradient></defs>
  <g transform="translate(${cx - w / 2} ${cy - h / 2})">
  ${cords ? [w * .1, w * .9].map((x) => `<path d="M${x} ${-h * .55} V${h * .1}" stroke="#2A1008" stroke-width="${h * .16}" stroke-linecap="round"/><path d="M${x} ${-h * .55} V${h * .1}" stroke="#C21E10" stroke-width="${h * .08}" stroke-linecap="round"/><circle cx="${x}" cy="${h * .1}" r="${h * .12}" fill="url(#${r})" stroke="#2A1008" stroke-width="${h * .05}"/>`).join('') : ''}
  <rect x="${h * .04}" y="${h * .1}" width="${w}" height="${h}" rx="${h * .15}" fill="#2A1008" opacity=".4"/>
  <rect width="${w}" height="${h}" rx="${h * .14}" fill="url(#${g})" stroke="#2A1008" stroke-width="${h * .09}"/>
  <rect x="${h * .11}" y="${h * .11}" width="${w - h * .22}" height="${h - h * .22}" rx="${h * .09}" fill="none" stroke="url(#${r})" stroke-width="${h * .055}"/>
  ${cords ? [w * .1, w * .9].map((x) => `<circle cx="${x}" cy="${h * .02}" r="${h * .1}" fill="url(#${r})" stroke="#2A1008" stroke-width="${h * .045}"/>`).join('') : ''}
  <text x="${w / 2}" y="${h * .5 + fs * .36}" text-anchor="middle" font-family="'Baloo 2'" font-weight="800" font-size="${fs}" fill="${col}" stroke="#2A1008" stroke-width="${fs * .14}" stroke-linejoin="round" paint-order="stroke">${esc(text)}</text></g>`;
}
const lift = (rim = 'rgba(255,220,140,.35)', sh = 'rgba(0,0,0,.55)') => `drop-shadow(0 0 14px ${rim}) drop-shadow(0 26px 30px ${sh})`;

// ---------------------------------------------------------------- type
let _m = null;
function measure(t, fs, family = "'Baloo 2'", weight = 800) {
  if (!_m) { _m = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); _m.setAttribute('width', 4000); _m.setAttribute('height', 300); _m.style.position = 'absolute'; _m.style.left = '-9999px'; document.body.appendChild(_m); }
  const e = document.createElementNS('http://www.w3.org/2000/svg', 'text'); e.setAttribute('font-family', family); e.setAttribute('font-weight', weight); e.setAttribute('font-size', fs); e.textContent = t; _m.appendChild(e);
  const w = e.getComputedTextLength(); e.remove(); return w;
}
/** Display line: Baloo 2 ExtraBold, gradient face (gold or cream), thick rosewood outline and a drop (the store
    headline). Fits to maxW. Returns the SVG and the size used. */
function display(text, x, y, size, { face = 'gold', maxW = W - 160, anchor = 'middle', drop = .075, stroke = .2 } = {}) {
  const fs = Math.min(size, Math.floor(size * maxW / measure(text, size))); const g = id('dg');
  const stops = face === 'gold' ? '<stop offset="0" stop-color="#FFFBE0"/><stop offset=".3" stop-color="#FFE58A"/><stop offset=".55" stop-color="#FFC93A"/><stop offset=".8" stop-color="#E39A26"/><stop offset="1" stop-color="#B8701A"/>'
    : face === 'red' ? '<stop offset="0" stop-color="#FFD8C8"/><stop offset=".45" stop-color="#FF7A5A"/><stop offset="1" stop-color="#C21E10"/>'
      : '<stop offset="0" stop-color="#FFFFFF"/><stop offset=".6" stop-color="#FFF3D6"/><stop offset="1" stop-color="#F2DDB0"/>';
  const t = esc(text);
  return { fs, s: `<defs><linearGradient id="${g}" x1="0" y1="${y - fs * .78}" x2="0" y2="${y + fs * .08}" gradientUnits="userSpaceOnUse">${stops}</linearGradient>
    <filter id="${g}s" x="-10%" y="-40%" width="120%" height="180%"><feDropShadow dx="0" dy="0" stdDeviation="${fs * .12}" flood-color="#000" flood-opacity=".55"/></filter></defs>
    <g filter="url(#${g}s)"><text x="${x}" y="${y + fs * drop}" text-anchor="${anchor}" font-family="'Baloo 2'" font-weight="800" font-size="${fs}" fill="rgba(10,4,6,.78)" stroke="rgba(10,4,6,.78)" stroke-width="${fs * stroke}" stroke-linejoin="round">${t}</text>
    <text x="${x}" y="${y}" text-anchor="${anchor}" font-family="'Baloo 2'" font-weight="800" font-size="${fs}" fill="url(#${g})" stroke="#2A1008" stroke-width="${fs * stroke}" stroke-linejoin="round" paint-order="stroke">${t}</text></g>` };
}
/** A story line (the F62 cutscene lines) as the trailer subtitle: cream (or gold for the key line) display type
    on a soft bottom veil, centred, 1-2 lines. */
function subtitle(lines, { y = H - 120, size = 66, face = 'cream', veil = true, z = 85, lead = 1.12 } = {}) {
  lines = [].concat(lines); let s = '';
  if (veil) { const g = id('sv'); const top = y - size * (lines.length * lead + .9);
    s += `<defs><linearGradient id="${g}" x1="0" y1="${top}" x2="0" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#0E070B" stop-opacity="0"/><stop offset=".45" stop-color="#0E070B" stop-opacity=".55"/><stop offset="1" stop-color="#0E070B" stop-opacity=".8"/></linearGradient></defs><rect x="0" y="${top}" width="${W}" height="${H - top}" fill="url(#${g})"/>`; }
  lines.forEach((l, i) => { s += display(l, W / 2, y - (lines.length - 1 - i) * size * lead, size, { face, maxW: W * .86 }).s; });
  return svg(s, z);
}
/** Vertical brush calligraphy (Ma Shan Zheng), gold with a rosewood rim and a warm glow; `shown` glyphs drawn,
    the next one half-brushed. */
function calligraphy(text, x, y, size, { shown = text.length, gap = .98, z = 80 } = {}) {
  const g = id('cg'); let s = `<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFBE0"/><stop offset=".45" stop-color="#FFE7A0"/><stop offset="1" stop-color="#E8B657"/></linearGradient>
    <filter id="${g}f" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${size * .12}"/></filter></defs>`;
  [...text].forEach((ch, i) => {
    if (i > shown) return;
    const yy = y + i * size * gap, part = i === shown ? .5 : 1;
    const clip = id('cc');
    s += `<defs><clipPath id="${clip}"><rect x="${x - size}" y="${yy - size}" width="${size * 2}" height="${size * 1.25 * part}"/></clipPath></defs>
      <g clip-path="url(#${clip})"><text x="${x}" y="${yy}" text-anchor="middle" font-family="'Ma Shan Zheng'" font-size="${size}" fill="#FFC850" opacity=".85" filter="url(#${g}f)">${ch}</text>
      <text x="${x}" y="${yy}" text-anchor="middle" font-family="'Ma Shan Zheng'" font-size="${size}" fill="url(#${g})" stroke="#2A1008" stroke-width="${size * .07}" stroke-linejoin="round" paint-order="stroke">${ch}</text></g>`;
    if (i === shown) s += `<circle cx="${x + size * .1}" cy="${yy - size * .2}" r="${size * .07}" fill="#FFF6C8"/>` + glow(x + size * .1, yy - size * .2, size * .4, '#FFE7A0', .9);
  });
  return svg(s, z);
}

// ---------------------------------------------------------------- the ink band (ui/kit/ink_wipe.dart)
/** A brush-lobed edge path filling from the edge line at y0 down to `to` (or up when to < y0). */
function inkEdge(y0, sd, shift, to, amp = 24) { let d = `M-20 ${to} L-20 ${(y0 + lobe(-20, sd, amp) + shift).toFixed(1)}`;
  for (let x = 0; x <= W + 20; x += 8) d += ` L${x} ${(y0 + lobe(x * 3 + sd * 500, sd, amp) + shift).toFixed(1)}`; return d + ` L${W + 20} ${to} Z`; }
/** The bottom ink wash: paler washes ahead of the edge, the ink, gold qi dust along the edge. */
function inkBottom(y0, { z = 88, seed = 1, op = .94 } = {}) {
  const g = id('ib'), r = rng(seed); let dust = '';
  for (let i = 0; i < Math.round(W / 15); i++) { const x = r() * W, d = -4 - r() * 40, rad = 1.2 + r() * 2.8; dust += `<circle cx="${x.toFixed(0)}" cy="${(y0 + lobe(x * 3 + seed * 500, seed) + d).toFixed(1)}" r="${rad.toFixed(1)}" fill="#FFD678" opacity="${(.35 + r() * .5).toFixed(2)}"/>`; }
  return svg(`<defs><linearGradient id="${g}" x1="0" y1="${y0 - 30}" x2="0" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#1E0E16" stop-opacity="${op * .85}"/><stop offset=".35" stop-color="#150A10" stop-opacity="${op}"/><stop offset="1" stop-color="#080305"/></linearGradient></defs>
    <path d="${inkEdge(y0, seed + 1.3, -30, H + 20)}" fill="#2A1420" opacity=".45"/><path d="${inkEdge(y0, seed + 1.3, -14, H + 20)}" fill="#1E0E16" opacity=".6"/>
    <path d="${inkEdge(y0, seed, 0, H + 20)}" fill="url(#${g})"/>${dust}`, z);
}
/** The boss entrance's ink band across the stage (cloud-edged top and bottom), alpha .94. */
function inkBand(yTop, yBot, { z = 12, seed = 3, op = .94 } = {}) {
  const g = id('ik');
  return svg(`<defs><linearGradient id="${g}" x1="0" y1="${yTop}" x2="0" y2="${yBot}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#241219"/><stop offset="1" stop-color="#0E070B"/></linearGradient>
    <mask id="${g}m"><rect width="${W}" height="${H}" fill="#000"/><path d="${inkEdge(yTop, seed, 0, yBot + 200, 30)}" fill="#fff"/><path d="${inkEdge(yBot, seed + 2.1, 0, H + 400, 30)}" fill="#000"/></mask></defs>
    <path d="${inkEdge(yTop, seed, -16, yBot, 30)}" fill="#2A1420" opacity=".35"/>
    <rect width="${W}" height="${H}" fill="url(#${g})" opacity="${op}" mask="url(#${g}m)"/>`, z);
}

// ---------------------------------------------------------------- the keyword plate (store art set 2)
/** Rosewood board with a gold rim, crest, studs, red tassels; the vermilion seal stamped on its left end; the
    keyword in gold display type. (cx, cy) its centre, pw its width; k scales the height and the details. */
function plate(key, hz, cx, cy, pw, { k = 1, z = 92, sealRot = -7, sub = '', noSeal = false } = {}) {
  const PH = 206 * k, px = cx - pw / 2 + 45 * k, py = cy - PH / 2, tx = px + (130 * k + pw - 36 * k) / 2;
  const avail = pw - 210 * k;
  const fsk = Math.min(140 * k, Math.floor(140 * k * avail / measure(key, 140 * k)));
  const g = id('pl');
  const s = `<defs>
    <linearGradient id="${g}k" x1="0" y1="${cy - fsk * .45}" x2="0" y2="${cy + fsk * .35}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFFBE0"/><stop offset=".3" stop-color="#FFE58A"/><stop offset=".55" stop-color="#FFC93A"/><stop offset=".85" stop-color="#E39A26"/><stop offset="1" stop-color="#B8701A"/></linearGradient>
    <linearGradient id="${g}f" x1="0" y1="${py}" x2="0" y2="${py + PH}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFF6C8"/><stop offset=".25" stop-color="#FFD45A"/><stop offset=".6" stop-color="#D69A2A"/><stop offset=".85" stop-color="#9A5E14"/><stop offset="1" stop-color="#E8B657"/></linearGradient>
    <linearGradient id="${g}w" x1="0" y1="${py}" x2="0" y2="${py + PH}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#7A3E1A"/><stop offset=".22" stop-color="#5A2A12"/><stop offset=".6" stop-color="#3A190C"/><stop offset="1" stop-color="#1A0804"/></linearGradient>
    <linearGradient id="${g}s" x1="0" y1="${py + 16 * k}" x2="0" y2="${py + PH * .5}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFFFFF" stop-opacity=".2"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
    <radialGradient id="${g}h" cx="${cx}" cy="${cy}" r="${pw * .62}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFC850" stop-opacity=".5"/><stop offset=".5" stop-color="#FFB030" stop-opacity=".14"/><stop offset="1" stop-color="#FFB030" stop-opacity="0"/></radialGradient></defs>
    <ellipse cx="${cx}" cy="${cy}" rx="${pw * .62}" ry="${PH}" fill="url(#${g}h)"/>
    ${[px + 70 * k, px + pw - 70 * k].map((x) => `<g><path d="M${x} ${py + PH - 10 * k} V${py + PH + 34 * k}" stroke="#2A1008" stroke-width="${10 * k}" stroke-linecap="round"/><path d="M${x} ${py + PH - 10 * k} V${py + PH + 34 * k}" stroke="#C21E10" stroke-width="${5 * k}" stroke-linecap="round"/>
      <circle cx="${x}" cy="${py + PH + 36 * k}" r="${11 * k}" fill="url(#${g}f)" stroke="#2A1008" stroke-width="${4 * k}"/>
      <path d="M${x - 11 * k} ${py + PH + 46 * k} L${x + 11 * k} ${py + PH + 46 * k} L${x + 15 * k} ${py + PH + 96 * k} Q${x} ${py + PH + 104 * k} ${x - 15 * k} ${py + PH + 96 * k}Z" fill="#C21E10" stroke="#2A1008" stroke-width="${4 * k}" stroke-linejoin="round"/></g>`).join('')}
    <rect x="${px}" y="${py + 10 * k}" width="${pw}" height="${PH}" rx="${36 * k}" fill="#0A0406" opacity=".6"/>
    <rect x="${px}" y="${py}" width="${pw}" height="${PH}" rx="${36 * k}" fill="url(#${g}f)" stroke="#2A1008" stroke-width="${7 * k}"/>
    <rect x="${px + 16 * k}" y="${py + 16 * k}" width="${pw - 32 * k}" height="${PH - 32 * k}" rx="${24 * k}" fill="url(#${g}w)" stroke="#2A1008" stroke-width="${4 * k}"/>
    <rect x="${px + 16 * k}" y="${py + 16 * k}" width="${pw - 32 * k}" height="${PH * .42}" rx="${24 * k}" fill="url(#${g}s)"/>
    <rect x="${px + 27 * k}" y="${py + 27 * k}" width="${pw - 54 * k}" height="${PH - 54 * k}" rx="${16 * k}" fill="none" stroke="#FFE7A0" stroke-width="${2.5 * k}" opacity=".75"/>
    ${[[px + 20 * k, py + 20 * k], [px + pw - 20 * k, py + 20 * k], [px + 20 * k, py + PH - 20 * k], [px + pw - 20 * k, py + PH - 20 * k]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="${15 * k}" fill="url(#${g}f)" stroke="#2A1008" stroke-width="${4 * k}"/><circle cx="${x}" cy="${y}" r="${5.5 * k}" fill="#C21E10"/>`).join('')}
    <g transform="translate(${px + pw / 2} ${py}) scale(${k})">
      <path d="M-70 4 Q-40 -36 0 -52 Q40 -36 70 4 Z" fill="url(#${g}f)" stroke="#2A1008" stroke-width="6" stroke-linejoin="round"/>
      <path d="M-34 0 Q-18 -22 0 -30 Q18 -22 34 0Z" fill="#FFF6C8" opacity=".55"/>
      <path d="M0 -40 L13 -20 L0 -2 L-13 -20Z" fill="#C21E10" stroke="#2A1008" stroke-width="4" stroke-linejoin="round"/></g>
    <text x="${tx}" y="${cy + fsk * .36 + 10 * k}" text-anchor="middle" font-family="'Baloo 2'" font-weight="800" font-size="${fsk}" fill="rgba(10,4,6,.7)" stroke="rgba(10,4,6,.7)" stroke-width="${fsk * .18}" stroke-linejoin="round">${esc(key)}</text>
    <text x="${tx}" y="${cy + fsk * .36}" text-anchor="middle" font-family="'Baloo 2'" font-weight="800" font-size="${fsk}" fill="url(#${g}k)" stroke="#2A1008" stroke-width="${fsk * .18}" stroke-linejoin="round" paint-order="stroke">${esc(key)}</text>
    <path d="M${px + 150 * k} ${py + 40 * k} l${7 * k} ${16 * k} l${16 * k} ${7 * k} l${-16 * k} ${7 * k} l${-7 * k} ${16 * k} l${-7 * k} ${-16 * k} l${-16 * k} ${-7 * k} l${16 * k} ${-7 * k}z" fill="#FFF6C8" opacity=".95"/>`;
  svg(s, z);
  if (hz && !noSeal) seal(hz, px + 26 * k, cy - 6 * k, 196 * k, sealRot, z + 4, { glowCol: 'rgba(0,0,0,.45)' });
  return { sx: px + 26 * k, sy: cy - 6 * k, ss: 196 * k, rot: sealRot };
}

// ---------------------------------------------------------------- F71A strip
function strip(hz, text, cx, y, k = 2, z = 95) {
  const d = el('div', 'strip', z); d.style.setProperty('--k', k); d.style.top = y + 'px'; d.style.left = cx + 'px'; d.style.transform = 'translateX(-50%)';
  d.innerHTML = `<span class="seal">${hz}</span><span>${esc(text)}</span>`; return d;
}

// ---------------------------------------------------------------- past life & betrayal pieces (placeholders)
/** The sword of light (F62 _SwordOfLight, drawn big): a white-gold jian with a gold guard, in a bloom of light.
    Layers: the bloom (screen) at z - 1, the blade at z, a star glint at the tip at z + 1. */
function swordOfLight(cx, cy, len, rot, z = 33) {
  const g = id('sw'), w = len * .07;
  const tr = `translate(${cx} ${cy}) rotate(${rot})`;
  svg(`<defs><filter id="${g}c" x="-400%" y="-40%" width="900%" height="180%"><feGaussianBlur stdDeviation="${w * 2.6}"/></filter>
      <filter id="${g}b" x="-400%" y="-40%" width="900%" height="180%"><feGaussianBlur stdDeviation="${w * .8}"/></filter></defs>
    <g transform="${tr}"><path d="M0 ${-len * 1.08} L${w * 2.2} ${-len * .1} L0 ${len * .05} L${-w * 2.2} ${-len * .1}Z" fill="#FFC850" opacity=".9" filter="url(#${g}c)"/>
    <path d="M0 ${-len * 1.03} L${w} ${-len * .1} L0 0 L${-w} ${-len * .1}Z" fill="#FFFFFF" filter="url(#${g}b)"/></g>`
    + glow(cx, cy, len * .22, '#FFF2B0', .8), z - 1, { blend: 'screen' });
  svg(`<defs><linearGradient id="${g}" x1="${-w * .5}" y1="0" x2="${w * .5}" y2="0" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFE7A0"/><stop offset=".45" stop-color="#FFFFFF"/><stop offset=".55" stop-color="#FFFBEA"/><stop offset="1" stop-color="#F2C860"/></linearGradient>
      <linearGradient id="${g}h" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF6C8"/><stop offset=".5" stop-color="#FFD45A"/><stop offset="1" stop-color="#B8812A"/></linearGradient></defs>
    <g transform="${tr}">
      <path d="M0 ${-len} L${w * .5} ${-len * .9} L${w * .5} ${-len * .04} L0 0 L${-w * .5} ${-len * .04} L${-w * .5} ${-len * .9}Z" fill="url(#${g})" stroke="#E8A030" stroke-width="${w * .08}" stroke-linejoin="round" opacity=".97"/>
      <path d="M0 ${-len * .97} V${-len * .05}" stroke="#FFFFFF" stroke-width="${w * .14}"/>
      <path d="M${-w * 1.9} ${w * .1} Q0 ${-w * .9} ${w * 1.9} ${w * .1} L${w * 1.5} ${w * .75} Q0 ${w * .1} ${-w * 1.5} ${w * .75}Z" fill="url(#${g}h)" stroke="#6A3414" stroke-width="${w * .1}" stroke-linejoin="round"/>
      <rect x="${-w * .3}" y="${w * .6}" width="${w * .6}" height="${len * .16}" rx="${w * .2}" fill="#8A2A14" stroke="#4A1A0C" stroke-width="${w * .1}"/>
      <path d="M${-w * .3} ${w * 1.2 + len * .03} h${w * .6} M${-w * .3} ${w * 1.2 + len * .07} h${w * .6} M${-w * .3} ${w * 1.2 + len * .11} h${w * .6}" stroke="#D69A2A" stroke-width="${w * .1}"/>
      <circle cx="0" cy="${w * .6 + len * .17}" r="${w * .4}" fill="url(#${g}h)" stroke="#6A3414" stroke-width="${w * .1}"/>
      <path d="M0 ${w * .6 + len * .17 + w * .4} q${w * .5} ${len * .05} ${w * .1} ${len * .1}" stroke="#C21E10" stroke-width="${w * .22}" fill="none" stroke-linecap="round"/></g>`, z);
  const a = (rot - 90) * Math.PI / 180, tx = cx + Math.cos(a) * len, ty = cy + Math.sin(a) * len, k = len * .09;
  svg(glow(tx, ty, k * 2, '#FFFFFF', .9) + `<path d="M${tx} ${ty - k * 1.6} L${tx + k * .16} ${ty - k * .16} L${tx + k * 1.6} ${ty} L${tx + k * .16} ${ty + k * .16} L${tx} ${ty + k * 1.6} L${tx - k * .16} ${ty + k * .16} L${tx - k * 1.6} ${ty} L${tx - k * .16} ${ty - k * .16}Z" fill="#FFFFFF"/>`, z + 1, { blend: 'screen' });
}
/** The faceless betrayer: a hooded, cloaked silhouette with smoky ink edges, red eyes and a red rim, an arm and a
    long blade from the hand at (hx, hy) to the tip at (bx, by). Drawn in a 400 x 900 box scaled to height h, feet
    centre at (x, y). It has no face: only the hood's void and two red eyes. */
function betrayer(x, y, h, { hx, hy, bx, by, eyes = 1, rim = 1 } = {}) {
  const k = h / 900, ox = x - 200 * k, oy = y - 900 * k, f = id('bt');
  const P = (px, py) => `${(ox + px * k).toFixed(1)} ${(oy + py * k).toFixed(1)}`;
  const body = `M${P(212, 0)} C${P(170, 30)} ${P(118, 70)} ${P(112, 150)} C${P(108, 196)} ${P(118, 222)} ${P(128, 240)}
    C${P(70, 258)} ${P(30, 300)} ${P(16, 370)} C${P(-6, 470)} ${P(-20, 640)} ${P(-70, 905)}
    L${P(-20, 858)} L${P(20, 912)} L${P(70, 864)} L${P(115, 914)} L${P(160, 868)} L${P(205, 916)} L${P(250, 870)} L${P(295, 914)} L${P(340, 866)} L${P(385, 912)} L${P(425, 860)} L${P(470, 905)}
    C${P(420, 640)} ${P(404, 470)} ${P(384, 370)} C${P(370, 300)} ${P(330, 258)} ${P(272, 240)}
    C${P(284, 218)} ${P(292, 190)} ${P(290, 150)} C${P(286, 80)} ${P(250, 40)} ${P(212, 0)}Z`;
  const face = `M${P(200, 92)} C${P(160, 96)} ${P(146, 140)} ${P(152, 182)} C${P(160, 214)} ${P(186, 226)} ${P(204, 226)} C${P(226, 226)} ${P(250, 212)} ${P(256, 180)} C${P(262, 138)} ${P(244, 94)} ${P(200, 92)}Z`;
  let arm = '', bl = '';
  if (hx != null) { const sx = ox + 340 * k, sy = oy + 300 * k, ang = Math.atan2(hy - sy, hx - sx), nx = -Math.sin(ang), ny = Math.cos(ang), aw = 44 * k;
    arm = `M${sx + nx * aw} ${sy + ny * aw} Q${(sx + hx) / 2 + nx * aw * 1.2} ${(sy + hy) / 2 + ny * aw * 1.2} ${hx + nx * aw * .5} ${hy + ny * aw * .5} L${hx - nx * aw * .5} ${hy - ny * aw * .5} Q${(sx + hx) / 2 - nx * aw * .6} ${(sy + hy) / 2 - ny * aw * .6} ${sx - nx * aw} ${sy - ny * aw}Z`;
    const L = Math.hypot(bx - hx, by - hy), a = Math.atan2(by - hy, bx - hx) * 180 / Math.PI, bw = 15 * k, gb = id('bl');
    bl = `<defs><linearGradient id="${gb}" x1="0" y1="${-bw}" x2="0" y2="${bw}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFFFFF"/><stop offset=".5" stop-color="#C8CCD8"/><stop offset="1" stop-color="#5A5E6A"/></linearGradient>
      <filter id="${gb}f" x="-10%" y="-400%" width="120%" height="900%"><feGaussianBlur stdDeviation="${bw * 1.2}"/></filter></defs>
      <g transform="translate(${hx} ${hy}) rotate(${a})"><rect x="${L * .1}" y="${-bw * 1.6}" width="${L * .9}" height="${bw * 3.2}" fill="#FF5A40" opacity=".55" filter="url(#${gb}f)"/>
      <path d="M${bw} ${-bw * .55} L${L * .9} ${-bw * .55} L${L} 0 L${L * .9} ${bw * .55} L${bw} ${bw * .55}Z" fill="url(#${gb})" stroke="#140610" stroke-width="${bw * .15}"/>
      <path d="M${bw * 1.2} ${-bw * .2} L${L * .93} ${-bw * .1}" stroke="#FFFFFF" stroke-width="${bw * .2}" opacity=".9"/>
      <rect x="${-bw * .2}" y="${-bw * 1.5}" width="${bw * .9}" height="${bw * 3}" rx="${bw * .3}" fill="#140610"/>
      <rect x="${-bw * 2.4}" y="${-bw * .45}" width="${bw * 2.3}" height="${bw * .9}" rx="${bw * .3}" fill="#140610"/></g>`; }
  const eye = (ex, rot) => `<g transform="translate(${P(ex, 168)}) rotate(${rot})">${glow(0, 0, 50 * k, '#FF3A2A', .95 * eyes)}<path d="M${-19 * k} 0 Q0 ${-9 * k} ${19 * k} ${-2 * k} Q0 ${6 * k} ${-19 * k} 0Z" fill="#FF6A4A" opacity="${eyes}"/><ellipse rx="${7 * k}" ry="${2.6 * k}" fill="#FFF0E0" opacity="${eyes}"/></g>`;
  const r = rng(13); let smoke = '';
  for (let i = 0; i < 9; i++) { const sx = 20 + r() * 360, sy = 300 + r() * 560, L = 60 + r() * 140, dir = sx < 200 ? -1 : 1;
    smoke += `<path d="M${P(sx, sy)} q${dir * L * .5 * k} ${-L * .3 * k} ${dir * L * k} ${-L * .9 * k}" stroke="#0A0408" stroke-width="${(10 + r() * 16) * k}" fill="none" stroke-linecap="round" opacity="${(.4 + r() * .4).toFixed(2)}"/>`; }
  return `<defs><filter id="${f}" x="-20%" y="-10%" width="140%" height="120%"><feTurbulence type="fractalNoise" baseFrequency="${(.018 / k).toFixed(4)}" numOctaves="3" seed="7"/><feDisplacementMap in="SourceGraphic" scale="${44 * k}"/></filter>
      <filter id="${f}r" x="-20%" y="-10%" width="140%" height="120%"><feGaussianBlur stdDeviation="${18 * k}"/></filter>
      <filter id="${f}s" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${9 * k}"/></filter>
      <linearGradient id="${f}g" x1="0" y1="${oy}" x2="0" y2="${y}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#0E0610"/><stop offset=".75" stop-color="#06030A"/><stop offset="1" stop-color="#06030A" stop-opacity="0"/></linearGradient></defs>
    <g filter="url(#${f}r)" opacity="${.85 * rim}"><path d="${body}" fill="#D8281A"/>${arm ? `<path d="${arm}" fill="#D8281A"/>` : ''}</g>
    <g filter="url(#${f}s)">${smoke}</g>
    <g filter="url(#${f})"><path d="${body}" fill="url(#${f}g)"/>${arm ? `<path d="${arm}" fill="#06030A"/>` : ''}</g>
    <path d="${face}" fill="#000000" opacity=".9"/>
    ${bl}${eye(180, 10)}${eye(226, -10)}`;
}
/** Vermilion screen cracks radiating from (cx, cy): a black gap, a red glow, a red core and a hot highlight. */
function cracks(cx, cy, seed, { n = 9, R = 1400, depth = 3, w = 1 } = {}) {
  const r = rng(seed); const segs = [];
  const grow = (x, y, a, len, d) => { let px = x, py = y; let pts = [[x, y]];
    const steps = 5 + Math.floor(r() * 4);
    for (let i = 0; i < steps; i++) { a += (r() - .5) * .38; const l = len / steps * (.6 + r() * .8); px += Math.cos(a) * l; py += Math.sin(a) * l; pts.push([px, py]);
      if (d > 0 && r() < .22) grow(px, py, a + (r() > .5 ? 1 : -1) * (.5 + r() * .7), len * (.35 + r() * .25), d - 1); }
    segs.push({ d: 'M' + pts.map((p) => p[0].toFixed(0) + ' ' + p[1].toFixed(0)).join(' L'), lvl: d }); };
  for (let i = 0; i < n; i++) grow(cx, cy, (i + r() * .7) / n * Math.PI * 2, R * (.55 + r() * .6), depth);
  const fg = id('ck');
  const ww = (lvl) => (1 + lvl * .7) * w;
  return `<defs><filter id="${fg}" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="${7 * w}"/></filter></defs>
    <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    ${segs.map((s) => `<path d="${s.d}" stroke="#FF3A2A" stroke-width="${ww(s.lvl) * 12}" opacity=".85" filter="url(#${fg})"/>`).join('')}
    ${segs.map((s) => `<path d="${s.d}" stroke="#0A0204" stroke-width="${ww(s.lvl) * 6}"/>`).join('')}
    ${segs.map((s) => `<path d="${s.d}" stroke="#FF3A2A" stroke-width="${ww(s.lvl) * 3}"/>`).join('')}
    ${segs.filter((s) => s.lvl >= depth - 1).map((s) => `<path d="${s.d}" stroke="#FFB09A" stroke-width="${ww(s.lvl) * 1}" opacity=".9"/>`).join('')}</g>`;
}
/** White soul shards and paper fragments (F62 _ShardPainter) bursting from (cx, cy). */
function shards(cx, cy, n, R, seed, { size = 1, paper = .35 } = {}) {
  const r = rng(seed); let s = ''; const g = id('sh');
  s += `<defs><filter id="${g}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${4 * size}"/></filter></defs>`;
  for (let i = 0; i < n; i++) { const a = r() * Math.PI * 2, d = R * (.15 + r() * .95), x = cx + Math.cos(a) * d, y = cy + Math.sin(a) * d * .8, rot = r() * 360, sc = size * (.6 + r() * 1.3);
    const trail = `<path d="M${x.toFixed(0)} ${y.toFixed(0)} L${(x - Math.cos(a) * 60 * sc).toFixed(0)} ${(y - Math.sin(a) * 48 * sc).toFixed(0)}" stroke="#FFFFFF" stroke-width="${6 * sc}" stroke-linecap="round" opacity=".35" filter="url(#${g})"/>`;
    if (r() < paper) s += trail + `<g transform="translate(${x.toFixed(0)} ${y.toFixed(0)}) rotate(${rot.toFixed(0)}) scale(${(sc * 2.2).toFixed(2)})"><rect x="-9" y="-11" width="18" height="22" rx="2" fill="#FBF1DC" stroke="#5A2A16" stroke-width="1.5"/><path d="M-5 -5h10M-5 -1h10M-5 3h7" stroke="#B0281A" stroke-width="1.2"/></g>`;
    else s += trail + `<g transform="translate(${x.toFixed(0)} ${y.toFixed(0)}) rotate(${rot.toFixed(0)}) scale(${(sc * 2.4).toFixed(2)})"><path d="M0 -13 L9 -3 L4 13 L-8 5Z" fill="#FFFFFF" stroke="#FFE7A0" stroke-width=".8"/><path d="M0 -13 L9 -3 L1 1Z" fill="#E8F0FF"/></g>`; }
  return s;
}

// ---------------------------------------------------------------- board-only overlays
/** A placeholder tag (art that stands in for art not made yet). */
function placeholder(lines, { x = 36, y = 36, right = false, bottom = false } = {}) {
  if (CLEAN) return;
  const d = el('div', 'ph', 990); d.innerHTML = '<b>PLACEHOLDER ART</b>' + [].concat(lines).map(esc).join('<br>');
  if (right) d.style.right = x + 'px'; else d.style.left = x + 'px';
  if (bottom) d.style.bottom = y + 'px'; else d.style.top = y + 'px';
}
/** A neutral store badge placeholder (not the trademark art). */
function badgePlaceholder(cx, cy, w, h) {
  return `<g transform="translate(${cx - w / 2} ${cy - h / 2})"><rect width="${w}" height="${h}" rx="${h * .16}" fill="#0B0B0E" stroke="#A8A8B0" stroke-width="${h * .03}"/>
    <rect x="${h * .08}" y="${h * .08}" width="${w - h * .16}" height="${h * .84}" rx="${h * .1}" fill="none" stroke="#5A5A62" stroke-width="${h * .02}" stroke-dasharray="${h * .08} ${h * .06}"/>
    <path d="M${h * .32} ${h * .28} L${h * .72} ${h * .5} L${h * .32} ${h * .72}Z" fill="none" stroke="#C8C8D0" stroke-width="${h * .04}" stroke-linejoin="round"/>
    <text x="${h * .9}" y="${h * .44}" font-family="Nunito" font-weight="800" font-size="${h * .2}" fill="#E8E8EE">Google Play badge</text>
    <text x="${h * .9}" y="${h * .72}" font-family="Nunito" font-weight="700" font-size="${h * .17}" fill="#A8A8B0">placeholder · official art at export</text></g>`;
}
/** 9:16 safe zones (TikTok / Reels / Shorts): the bottom 20% (caption, CTA, nav), the right action column, the
    top bar; text and CTA must stay inside the clear area. */
function safeOverlay() {
  const z = 980, red = 'rgba(255,50,80,.22)', line = 'rgba(255,90,110,.85)';
  svg(`<rect x="0" y="${H * .8}" width="${W}" height="${H * .2}" fill="${red}"/><rect x="${W - 150}" y="${H * .36}" width="150" height="${H * .44}" fill="${red}"/>
    <rect x="0" y="0" width="${W}" height="130" fill="${red}"/>
    <rect x="60" y="130" width="${W - 210}" height="${H * .8 - 130}" fill="none" stroke="${line}" stroke-width="3" stroke-dasharray="18 12"/>
    <path d="M0 ${H / 3} H${W}" stroke="rgba(120,220,255,.8)" stroke-width="3" stroke-dasharray="10 10"/>
    ${[['top bar', 40, 80], ['caption · CTA · nav (bottom 20%)', 40, H * .8 + 60], ['actions', W - 140, H * .36 + 46]].map(([t, x, y]) => `<text x="${x}" y="${y}" font-family="Nunito" font-weight="800" font-size="30" fill="#FFFFFF" stroke="#7A0010" stroke-width="6" paint-order="stroke">${t}</text>`).join('')}
    <text x="72" y="${H / 3 - 14}" font-family="Nunito" font-weight="800" font-size="28" fill="#FFFFFF" stroke="#004A6A" stroke-width="6" paint-order="stroke">top third: on-screen text</text>`, z);
}
/** A soft vignette over the whole frame. */
function vignette(op = .55, z = 84) { const g = id('vg');
  return svg(`<defs><radialGradient id="${g}" cx="${W / 2}" cy="${H / 2}" r="${Math.hypot(W, H) * .56}" gradientUnits="userSpaceOnUse"><stop offset=".55" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity="${op}"/></radialGradient></defs><rect width="${W}" height="${H}" fill="url(#${g})"/>`, z); }

/** Loads the fonts (text is measured), builds the frame, waits for every picture, then flags body[data-ready]. */
function start(build) {
  Promise.all([document.fonts.load('800 100px "Baloo 2"'), document.fonts.load('700 30px "Nunito"'), document.fonts.load('800 30px "Nunito"'),
    document.fonts.load('50px "Ma Shan Zheng"', '天下第一修炼突破战法首領锻造闭关开脉凝气海筑基金丹醒仙三')])
    .then(() => { build(); return Promise.all(waits); }).then(() => { document.body.dataset.ready = '1'; });
}
