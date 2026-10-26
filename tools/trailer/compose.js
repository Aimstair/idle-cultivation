// Frame composer for the animated trailer: renderAt(T) clears the stage and draws, for the cut in the URL
// (?cut=30|15, &v=916, &cta=play), the shot(s) live at T: one shot, or two inside a transition (ink wipe, whip
// pan, dissolve, diagonal split), then the full-frame flashes and fades. Resolves once every picture is decoded
// and the frame has painted, so a screenshot right after is complete.
/* eslint-disable no-unused-vars */
const TL = CUTS[Q.get('cut') || '30'];
const SHOTS_T = TL.shots;

function shotAt(T) { let i = SHOTS_T.findIndex((s) => T >= s.t0 && T < s.t1); if (i < 0) i = T < 0 ? 0 : SHOTS_T.length - 1; return i; }
function drawShot(s, T, o = {}) {
  const def = SH[s.id]; const lt = T - (s.base != null ? s.base : s.t0);
  return grp(o.z || 1, { tf: o.tf || '', op: o.op, filter: o.filter || '', clip: o.clip || '', iso: true }, () => {
    if (!def) { svg(`<rect width="${W}" height="${H}" fill="#222"/><text x="60" y="120" font-size="60" fill="#fff" font-family="Nunito">${s.id} t=${lt.toFixed(2)}</text>`, 1); return; }
    grp(1, { iso: true }, () => def.scene(lt, s.ev, s));
    if (!o.noUi && def.ui) grp(2, { iso: true }, () => def.ui(lt, s.ev, s));
  });
}
/** The diagonal edge of the split wipe at progress p (0 = all A, 1 = all B), as a CSS polygon for B. */
function diagClip(p, slope = 240) {
  const x = lerp(W + slope + 40, -40, p);
  return { clip: `polygon(${x}px 0px, ${W + 400}px 0px, ${W + 400}px ${H}px, ${x - slope}px ${H}px)`, x };
}

function compose(T) {
  const i = shotAt(T), s = SHOTS_T[i];
  // a transition around the cut into shot i (T just after it) or into shot i + 1 (T just before it)
  let tr = null, A = null, B = null;
  const into = (j) => TL.trans.find((x) => x.to === SHOTS_T[j]?.id);
  const tn = into(i + 1), tc = into(i);
  if (tn && T >= SHOTS_T[i + 1].t0 - tn.pre) { tr = tn; A = s; B = SHOTS_T[i + 1]; }
  else if (tc && T < s.t0 + tc.post) { tr = tc; A = SHOTS_T[i - 1]; B = s; }
  if (!tr) { drawShot(s, T); return; }
  const at = B.t0, p = (T - (at - tr.pre)) / (tr.pre + tr.post); // 0..1 across the transition
  if (tr.type === 'ink') {
    const ip = T < at ? kk(T, at - tr.pre, tr.pre) : 1 + kk(T, at, tr.post);
    drawShot(T < at ? A : B, T, { z: 1 });
    inkWipe(ip, 50, { dir: tr.dir });
    if (tr.rest && SH[A.id].ui) { // the outgoing line rests on the ink, then fades as the ink leaves
      const op = T < at ? 1 : 1 - kk(T, at + .05, .2);
      if (op > 0) grp(60, { op }, () => SH[A.id].ui(Math.min(T - A.t0, A.t1 - A.t0 - .001), A.ev, A));
    }
  } else if (tr.type === 'whip') {
    // one continuous pan: A slides out left while B follows in from the right, smeared by motion blur
    const P = EZ.io(p), v = Math.sin(Math.PI * clamp(p)), bl = Math.round(Math.min(80, v * 95));
    motionBlurDef(bl);
    const f = bl > 0 ? `url(#mb${bl})` : '';
    drawShot(A, T, { z: 1, tf: `translate(${(-P * W).toFixed(1)}px,0px)`, filter: f });
    drawShot(B, T, { z: 2, tf: `translate(${((1 - P) * W).toFixed(1)}px,0px)`, filter: f });
    svg(streaks(70, 0, 0, W, H, 0, 700 * v + 100, '#FFFFFF', .3 * v, 91 + fr(T), 3), 50, { blend: 'screen' });
  } else if (tr.type === 'dissolve') {
    const q = EZ.sm(p);
    drawShot(A, T, { z: 1 });
    drawShot(B, T, { z: 2, op: q });
    if (tr.seam) { // the forge split's seam sweeps across as the night sky dissolves in
      const x = lerp(1120, W + 300, EZ.io(p)), sl = VERT ? 0 : 240;
      if (!VERT) svg(`<g opacity="${(1 - q).toFixed(3)}"><path d="M${x} 0 L${x - sl} ${H}" stroke="#2A1008" stroke-width="16"/><path d="M${x} 0 L${x - sl} ${H}" stroke="#FFD45A" stroke-width="7"/><path d="M${x} 0 L${x - sl} ${H}" stroke="#FFF6C8" stroke-width="2"/></g>`, 40);
    }
  } else if (tr.type === 'diag') {
    const q = EZ.io(p), d = diagClip(q, VERT ? 520 : 240);
    drawShot(A, T, { z: 1 });
    drawShot(B, T, { z: 2, clip: d.clip });
    const sl = VERT ? 520 : 240;
    svg(`<path d="M${d.x} -10 L${d.x - sl} ${H + 10}" stroke="#2A1008" stroke-width="18"/><path d="M${d.x} -10 L${d.x - sl} ${H + 10}" stroke="#FFD45A" stroke-width="8"/><path d="M${d.x} -10 L${d.x - sl} ${H + 10}" stroke="#FFF6C8" stroke-width="2.5"/>`
      + glow(d.x - sl / 2, H / 2, 300, '#FFE7A0', .5), 40, { blend: 'normal' });
  }
}
/** A horizontal motion-blur filter (feGaussianBlur along x only), defined once per strength. */
function motionBlurDef(px) {
  if (px < 1 || document.getElementById('mb' + px)) return;
  const d = el('div', 'L', 0); d.innerHTML = `<svg width="0" height="0" style="position:absolute"><filter id="mb${px}" x="-10%" y="0%" width="120%" height="100%" color-interpolation-filters="sRGB"><feGaussianBlur stdDeviation="${px} 0" edgeMode="duplicate"/></filter></svg>`;
}
function flashes(T) {
  for (const f of TL.fx) {
    if (T < f.t0 || T >= f.t1) continue;
    const q = (T - f.t0) / (f.t1 - f.t0);
    let a = f.shape === 'hold' ? 1 : f.shape === 'out' ? 1 - EZ.sm(q) : f.shape === 'in' ? EZ.sm(q)
      : (T - f.t0 < f.in ? (T - f.t0) / f.in : f.t1 - T < f.out ? (f.t1 - T) / f.out : 1);
    a = clamp(a) * f.a;
    if (a > .002) svg(`<rect width="${W}" height="${H}" fill="${f.col}" opacity="${a.toFixed(3)}"/>`, 200, { blend: f.blend || '' });
  }
}

const READY = Promise.all([document.fonts.load('800 100px "Baloo 2"'), document.fonts.load('700 30px "Baloo 2"'), document.fonts.load('700 30px "Nunito"'), document.fonts.load('800 30px "Nunito"'),
  document.fonts.load('50px "Ma Shan Zheng"', '天下第一修炼突破战法首領锻造闭关开脉凝气海筑基金丹醒仙三铁骨启程')]);
/** Draw the frame at time T (seconds). Resolves after the pictures are decoded and two frames have painted. */
window.renderAt = async (T) => {
  await READY;
  c.innerHTML = ''; waits.length = 0; CUR = null;
  compose(T); flashes(T);
  await Promise.all(waits);
  await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
  return true;
};
window.CUT_INFO = { dur: TL.dur, fps: FPS, shots: SHOTS_T.map((s) => [s.id, s.t0, s.t1]) };
document.body.dataset.ready = '1';
