// The animated trailer, shots P16-P18 (grow: the forge and body tempering, even while you sleep; the end card).
/* eslint-disable no-unused-vars */

// ---------------------------------------------------------------- P16 · GROW STRONGER (the forge | body tempering)
/** The hammer angle: raised, swinging down onto each hit, bouncing back up. */
function hammerAng(t, hits) {
  let a = -30;
  for (const h of hits) { if (t >= h - .16 && t < h) a = lerp(-30, 4, EZ.in(kk(t, h - .16, .16))); else if (t >= h && t < h + .35) a = lerp(4, -30, EZ.out((t - h) / .35)); }
  return a;
}
const ANVIL_DEFS = `<defs><linearGradient id="f43irA" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#E4DEEC"/><stop offset=".5" stop-color="#8A8E98"/><stop offset="1" stop-color="#3E424C"/></linearGradient>
  <linearGradient id="f43faceA" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#FFFFFF"/><stop offset=".5" stop-color="#C8CED8"/><stop offset="1" stop-color="#7E8698"/></linearGradient>
  <linearGradient id="f43wdA" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8A4A26"/><stop offset="1" stop-color="#3A190C"/></linearGradient>
  <linearGradient id="f43hdA" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF6C8"/><stop offset=".5" stop-color="#FFD45A"/><stop offset="1" stop-color="#9A5E14"/></linearGradient>
  <radialGradient id="f43hotA" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#FFF2A0"/><stop offset=".5" stop-color="#FFA020" stop-opacity=".8"/><stop offset="1" stop-color="#E8301A" stop-opacity="0"/></radialGradient></defs>`;
SH.P16 = {
  scene(lt, ev) {
    const d = 1.5, q = EZ.io(lt / d), hits = ev.hits;
    const lastHit = hits.filter((h) => lt >= h).pop(), ha = lastHit != null ? lt - lastHit : 9;
    // the seam between the halves: a diagonal in 16:9, a shallow one in 9:16; it slides 40 px
    const seam = VERT ? { y0: 1060 + 40 * q, y1: 1230 + 40 * q } : { x0: 1120 - 40 * q, x1: 880 - 40 * q };
    // --- the hot springs (body tempering): slow pan left, steam rising
    const pan = -30 * lt;
    grp(0, { iso: true }, () => {
      if (!VERT) ground('ground04_ember_hot_springs', { s: 2.75, ox: 860 + pan, oy: -520, z: 0 });
      else ground('ground04_ember_hot_springs', { s: 2.75, ox: -6 + pan, oy: 380, z: 0 });
      const hx = VERT ? 360 : 1420, hy = VERT ? 1910 : 1010, hh = VERT ? 760 : 820, cy = hy - hh * .5;
      svg(glow(hx + 30, cy, 520, '#FF9A50', .4 + .05 * Math.sin(lt * 4)), 2, { blend: 'screen' });
      put(HERO + 'f_train_cutout.png', { x: hx + pan * .4, y: hy, h: hh, z: 6, filter: 'drop-shadow(0 0 18px rgba(255,150,80,.7)) drop-shadow(0 26px 30px rgba(0,0,0,.5))' });
      const r = rng(161); let steam = '';
      for (let i = 0; i < 16; i++) { const x0 = (VERT ? 0 : 1050) + r() * (VERT ? 1080 : 870), y0 = (VERT ? 1300 : 700) + r() * 300, sp = 40 + r() * 50, life = 2.5 + r();
        const age = (lt + r() * life) % life, e = age / life; steam += `<ellipse cx="${(x0 + 30 * Math.sin(age + i)).toFixed(0)}" cy="${(y0 - sp * age * 2).toFixed(0)}" rx="${((120 + r() * 160) * (1 + .5 * e)).toFixed(0)}" ry="${((40 + r() * 50) * (1 + .3 * e)).toFixed(0)}" fill="#FFF2E8" opacity="${((.18 + r() * .2) * Math.sin(e * Math.PI)).toFixed(3)}"/>`; }
      const f = id('stm'), per = .7; let rp = '';
      for (let k = Math.floor(lt / per) - 2; k <= Math.floor(lt / per); k++) { const a = lt - k * per; if (a < 0 || a > 1.4) continue; const e = EZ.out(a / 1.4); rp += ring(hx - 10, cy + 10, 220 + 260 * e, '#FF8A3A', 5 * (1 - e) + 1, .6 * (1 - e), .3); }
      svg(`<defs><filter id="${f}"><feGaussianBlur stdDeviation="22"/></filter></defs><g filter="url(#${f})">${steam}</g>` + rp
        + motesA(40, VERT ? 0 : 1100, VERT ? 1150 : 150, W, VERT ? 1900 : 900, 162, lt, { vy: -60, col: '#FF9A40', core: '#FFF2A0' }), 7, { blend: 'screen' });
      const ia = lt - ev.iron;
      if (ia >= 0) {
        const bx = VERT ? 800 : 1700, by = VERT ? 1500 : 150;
        grp(8, { tf: `translate(${(30 * (1 - EZ.out(ia / .3))).toFixed(1)}px,0px)`, op: clamp(ia / .2) }, () => svg(bannerSvg(bx, by, 330, 76, 'Iron Bone', 44, { col: '#FFD45A' }), 1));
        sealA('铁骨', bx - 180, by + 2, 104, -7, 9, lt, ev.iron + .08);
      }
    });
    // --- the forge (left / top), clipped by the seam
    const clip = VERT ? `polygon(0px 0px, ${W}px 0px, ${W}px ${seam.y0}px, 0px ${seam.y1}px)` : `polygon(0px 0px, ${seam.x0}px 0px, ${seam.x1}px ${H}px, 0px ${H}px)`;
    const fc = VERT ? { s: 2.6, tx: 20, ty: 640, sx: 540, sy: 879 } : { s: 3.2, tx: -100, ty: 300, sx: 540, sy: 594 };
    const push = { s: 1 + .06 * EZ.sm(lt / d), ox: fc.sx, oy: fc.sy };
    grp(10, { clip, iso: true }, () => {
      svg(`<defs><radialGradient id="fgA" cx="${fc.sx}" cy="${fc.sy + 100}" r="1100" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#7A2E1E"/><stop offset=".45" stop-color="#3A1418"/><stop offset="1" stop-color="#120608"/></radialGradient></defs><rect width="${W}" height="${H}" fill="url(#fgA)"/>`
        + glow(fc.sx, fc.sy, 700, '#FF7A30', .25 + .35 * Math.exp(-ha / .25)), 0);
      layer(1, push, .5, () => pic(BG + 'battle/map04_far.svg', VERT ? { x: -300, y: 250, w: 1700, h: 1220, z: 1, opacity: .22, filter: 'saturate(.4) brightness(.6)' } : { x: -300, y: -200, w: 1920, h: 1378, z: 1, opacity: .25, filter: 'saturate(.4) brightness(.6)' }));
      layer(2, push, 1, () => {
        const hot = Math.exp(-ha / .3);
        svg(ANVIL_DEFS + `<g transform="translate(${fc.tx} ${fc.ty}) scale(${fc.s})">
          <ellipse cx="195" cy="188" rx="96" ry="12" fill="#120604" opacity=".6"/>
          <path d="M130 150 H260 L254 190 H136Z" fill="url(#f43wdA)" stroke="#2A1008" stroke-width="3" stroke-linejoin="round"/>
          <path d="M140 160 h18 M150 176 h26 M228 162 h14 M222 178 h20" stroke="#2A1008" stroke-width="2" stroke-linecap="round" opacity=".6"/>
          <path d="M160 132 H230 L236 152 H154Z" fill="url(#f43irA)" stroke="#2A1008" stroke-width="3" stroke-linejoin="round"/>
          <path d="M172 116 H218 V132 H172Z" fill="#6E7482" stroke="#2A1008" stroke-width="2.5"/>
          <path d="M96 102 C96 94 104 90 114 90 H282 C296 90 304 96 304 104 V110 C304 114 300 116 294 116 H130 C116 116 104 112 96 102Z" fill="url(#f43irA)" stroke="#2A1008" stroke-width="3" stroke-linejoin="round"/>
          <path d="M118 94 H280" stroke="url(#f43faceA)" stroke-width="3" stroke-linecap="round" opacity=".9"/>
          <ellipse cx="200" cy="92" rx="${(52 + 10 * hot).toFixed(1)}" ry="${(7 + 3 * hot).toFixed(1)}" fill="url(#f43hotA)"/></g>`, 2);
        // the blade on the anvil, glowing hotter on each hit
        const bx = fc.tx + 200 * fc.s - 50, by = fc.ty + 80 * fc.s;
        put(UI + 'items/swords/leg_thunder_hawks_talon.svg', { x: bx + 40, y: by - 10, w: VERT ? 340 : 400, ax: .5, ay: .5, rot: 47, z: 3, filter: `drop-shadow(0 0 ${(30 + 30 * hot).toFixed(0)}px rgba(255,190,80,.95))` });
        // the hammer, pivoting on the end of its handle
        const pvx = fc.tx + 306 * fc.s, pvy = fc.ty + 138 * fc.s, ang = lerp(12, -22, (hammerAng(lt, hits) + 30) / 34);
        svg(`<g transform="rotate(${ang.toFixed(2)} ${pvx} ${pvy}) translate(${fc.tx} ${fc.ty}) scale(${fc.s})"><g transform="translate(14 -14)">
          <path d="M292 152 L238 76" stroke="#2A1008" stroke-width="12" stroke-linecap="round"/><path d="M292 152 L238 76" stroke="url(#f43wdA)" stroke-width="7" stroke-linecap="round"/>
          <g transform="rotate(-54 236 70)"><rect x="210" y="56" width="52" height="28" rx="5" fill="url(#f43hdA)" stroke="#2A1008" stroke-width="3"/><rect x="216" y="61" width="18" height="6" rx="2" fill="#FFFFFF" opacity=".75"/></g></g></g>`, 4);
      });
      // the spark burst of each hit
      grp(5, { tf: camTf(push), blend: 'screen' }, () => {
        let s = '';
        hits.forEach((h, k) => { const a = lt - h; if (a < 0 || a > .6) return; const r2 = rng(166 + k * 7), e = EZ.out(a / .6);
          for (let i = 0; i < 60; i++) { const an = -Math.PI * (.05 + r2() * .9), r0 = 20 + r2() * 90, Ls = (60 + r2() * 260) * (VERT ? .8 : 1), dd = r0 + Ls * 1.6 * e;
            const x0 = fc.sx + dd * Math.cos(an), y0 = fc.sy + dd * Math.sin(an) + 260 * a * a, len = Ls * .35 * (1 - e) + 6;
            s += `<path d="M${x0.toFixed(0)} ${y0.toFixed(0)} l${(-len * Math.cos(an)).toFixed(0)} ${(-len * Math.sin(an)).toFixed(0)}" stroke="${r2() > .4 ? '#FFE7A0' : '#FF9A30'}" stroke-width="${((2 + r2() * 5) * (1 - e * .6)).toFixed(1)}" stroke-linecap="round" opacity="${(1 - e).toFixed(2)}"/>`; }
          s += glow(fc.sx, fc.sy, 420, '#FF9A30', .85 * (1 - e)) + glow(fc.sx, fc.sy, 150, '#FFFFFF', 1 - e); });
        svg(s + motesA(30, fc.sx - 500, fc.sy - 500, fc.sx + 500, fc.sy + 200, 167, lt, { vy: -120, col: '#FF9A40', core: '#FFF2A0', size: .8 }), 1);
      });
      // the payoff: the Immortal rarity frame with the blade, then +10
      const ia = lt - hits[0] - .08, ib = lt - hits[1] - .08;
      const ix = VERT ? 250 : 500, iy = VERT ? 760 : 210, bw = VERT ? 170 : 200;
      if (ia >= 0) {
        const k = stampK(ia * 1000);
        grp(15, { tf: `translate(${ix}px,${iy}px) scale(${k.s.toFixed(3)}) translate(${-ix}px,${-iy}px)`, op: k.o }, () => {
          svg(rays(ix, iy, 20, 600, '#FFE7A0', .4, 7), 0, { blend: 'screen' });
          put(UI + 'kit/rarity/rarity_immortal.svg', { x: ix, y: iy, w: bw, ax: .5, ay: .5, rot: 6, z: 1, filter: 'drop-shadow(0 0 34px #FFB030) drop-shadow(0 10px 12px rgba(0,0,0,.6))' });
          put(UI + 'items/swords/leg_thunder_hawks_talon.svg', { x: ix, y: iy - 4, w: bw * .88, ax: .5, ay: .5, rot: 6, z: 2 });
          svg(bannerSvg(ix, iy + bw * .7, 230, 62, 'Immortal', 38, { col: '#FFD45A', cords: false }), 3);
        });
        ringBurst(ix, iy, bw * .4, bw * 1.3, lt, hits[0] + .2, 16, 5, .6);
      }
      if (ib >= 0) { const k = stampK(ib * 1000); const px = VERT ? 840 : 690, py = VERT ? 700 : 140;
        grp(17, { tf: `translate(${px}px,${py}px) scale(${k.s.toFixed(3)}) translate(${-px}px,${-py}px)`, op: k.o }, () => svg(bannerSvg(px, py, 120, 60, '+10', 40, { col: '#9BE07C', cords: false }), 1)); }
    });
    // the gold seam
    const line = VERT ? `M-10 ${seam.y1 + 2} L${W + 10} ${seam.y0 - 2}` : `M${seam.x0 + 5} -10 L${seam.x1 - 5} ${H + 10}`;
    svg(`<path d="${line}" stroke="#2A1008" stroke-width="16"/><path d="${line}" stroke="#FFD45A" stroke-width="7"/><path d="${line}" stroke="#FFF6C8" stroke-width="2"/>`, 20);
  },
  ui(lt, ev) {
    if (!VERT) { inkBottom(905, { seed: 16 }); plateA('GROW STRONGER', '锻造', 960, 990, 820, lt, ev.plate, ev.seal, { k: .72 }); }
    else { veilTop(560, .6); plateA('GROW STRONGER', '锻造', 495, 230, 840, lt, ev.plate, ev.seal, { k: .74, z: 92 }); }
  },
};

// ---------------------------------------------------------------- P17 · EVEN WHILE YOU SLEEP (night to dawn)
SH.P17 = {
  scene(lt, ev) {
    const d = 1.5, pr = EZ.io(lt / d);
    const L = VERT ? { hx: 520, base: 1500, h: 820 } : { hx: 960, base: 880, h: 720 };
    const { hx, base, h } = L;
    const cam = { s: 1 + .05 * EZ.sm(lt / d), ox: hx, oy: base - h * .5 };
    const mx = VERT ? 170 : 250, my = VERT ? 820 : 300, sx = VERT ? 910 : 1680, sy = VERT ? 1080 : 520;
    const ax = (mx + sx) / 2, ay = Math.min(my, sy) - (VERT ? 380 : 330);
    const B = (u) => [(1 - u) ** 2 * mx + 2 * (1 - u) * u * ax + u * u * sx, (1 - u) ** 2 * my + 2 * (1 - u) * u * ay + u * u * sy];
    layer(0, cam, .3, () => {
      const g = id('sk'), gn = id('sn');
      svg(`<defs><linearGradient id="${g}" x1="0" y1="0" x2="${W}" y2="${H * .7}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#160F38"/><stop offset=".32" stop-color="#3E3070"/><stop offset=".58" stop-color="#9A6A9E"/><stop offset=".8" stop-color="#F09A82"/><stop offset="1" stop-color="#FFD08A"/></linearGradient>
        <linearGradient id="${gn}" x1="0" y1="0" x2="0" y2="${H}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#0A0820"/><stop offset=".6" stop-color="#1E1844"/><stop offset="1" stop-color="#3A2E60"/></linearGradient></defs>
        <rect x="-200" y="-200" width="${W + 400}" height="${H + 400}" fill="url(#${g})"/><rect x="-200" y="-200" width="${W + 400}" height="${H + 400}" fill="url(#${gn})" opacity="${(.8 * (1 - pr)).toFixed(3)}"/>`
        + motesA(70, 0, 0, W * .55, H * .6, 66, lt, { vy: 0, vx: 3, col: '#E8DFFF', core: '#FFFFFF', size: .5 }), 0);
      // the sun brightens as the moon arcs over to it
      const sun = .25 + .75 * EZ.sm(kk(lt, .4, 1.1));
      svg(glow(sx, sy, 640, '#FFD48A', .85 * sun) + `<circle cx="${sx}" cy="${sy}" r="118" fill="#FFF4CC" opacity="${sun.toFixed(3)}"/>` + glow(sx, sy, 210, '#FFFFFF', .6 * sun), 1);
    });
    layer(2, cam, .5, () => {
      const ridge = (seed, b0, amp, col, op) => { const r = rng(seed), ph = [r() * 6, r() * 6, r() * 6]; let dd = `M-10 ${H + 10} L-10 ${b0}`;
        for (let x = -10; x <= W + 10; x += 12) dd += ` L${x} ${(b0 - amp * (.5 * Math.abs(Math.sin(x * .0042 + ph[0])) + .32 * Math.abs(Math.sin(x * .011 + ph[1])) + .18 * Math.sin(x * .026 + ph[2]))).toFixed(1)}`;
        return `<path d="${dd} L${W + 10} ${H + 10}Z" fill="${col}" opacity="${op}"/>`; };
      const rb = VERT ? 1150 : 640;
      svg(ridge(3, rb, 200, '#6A4A86', .5) + ridge(5, rb + 80, 170, '#5A3A70', .7) + ridge(8, rb + 160, 140, '#3E2650', .85), 1);
      // the dotted arc and the moon travelling it
      const u = .06 + .84 * pr, [px, py] = B(u), pts = []; for (let k = 0; k <= 16; k++) pts.push(B(Math.max(0, u - .25 + k * .25 / 16)));
      const m = id('cres'), fb = id('arcb');
      svg(`<defs><filter id="${fb}"><feGaussianBlur stdDeviation="8"/></filter></defs>
        <path d="M${mx} ${my} Q ${ax} ${ay} ${sx} ${sy}" fill="none" stroke="#FFC850" stroke-width="16" opacity=".3" filter="url(#${fb})"/>
        <path d="M${mx} ${my} Q ${ax} ${ay} ${sx} ${sy}" fill="none" stroke="#FFE7A0" stroke-width="7" stroke-dasharray="3 22" stroke-linecap="round" opacity=".85"/>
        <polyline points="${pts.map((p) => p[0].toFixed(0) + ',' + p[1].toFixed(0)).join(' ')}" fill="none" stroke="#FFF6C8" stroke-width="10" stroke-linecap="round" opacity=".55" filter="url(#${fb})"/>`
        + glow(px, py, 220, '#D8D0FF', .6) + `<mask id="${m}"><rect width="${W}" height="${H}" fill="#fff"/><circle cx="${px + 37}" cy="${py - 24}" r="74" fill="#000"/></mask><circle cx="${px}" cy="${py}" r="80" fill="#F4F2FF" mask="url(#${m})"/>`, 2);
      const bp = EZ.out(kk(lt, .15, .35));
      if (bp > 0) grp(3, { op: bp, tf: `translate(0px,${(-12 * (1 - bp)).toFixed(1)}px)` }, () => svg(bannerSvg((mx + sx) / 2, VERT ? 690 : 96, 380, 82, 'Up to 8 h offline', 42), 1));
    });
    layer(4, cam, .7, () => {
      const r = rng(61); let cl = '';
      const cy0 = VERT ? 1240 : 720;
      for (let i = 0; i < 50; i++) { const x = r() * (W + 400) - 200 + (r() > .5 ? 1 : -1) * 25 * lt, y = cy0 + r() * (H - cy0), w = 170 + r() * 280; cl += `<ellipse cx="${x.toFixed(0)}" cy="${y.toFixed(0)}" rx="${w.toFixed(0)}" ry="${(w * .3).toFixed(0)}" fill="${r() > .5 ? '#FBE8E8' : '#E8CFE6'}" opacity="${(.55 + r() * .4).toFixed(2)}"/>`; }
      const f = id('cb');
      svg(`<defs><filter id="${f}"><feGaussianBlur stdDeviation="7"/></filter></defs><g filter="url(#${f})">${cl}</g>`, 1);
    });
    const top = base - h;
    const icons = VERT
      ? [['hub/cur_stone', 790, top + 40, 130, -12, 1090, top - 200], ['hub/cur_stone', 900, top + 330, 104, 14, 1100, top + 120], ['items/techniques/res_qi', 210, top + 300, 120, 0, -20, top + 140],
        ['items/materials/ore_spirit_crystal', 280, top + 40, 112, -8, 40, top - 200], ['items/swords/jian_t2_spirit_steel', 900, top + 560, 130, 8, 1100, top + 720], ['hub/cur_stone', 160, top + 560, 92, -16, -30, top + 700], ['hub/cur_stone', 640, top - 90, 70, 10, 900, top - 330]]
      : [['hub/cur_stone', hx + 420, top + 60, 130, -12, W + 30, top - 160], ['hub/cur_stone', hx + 560, top + 330, 104, 14, W + 40, top + 200], ['items/techniques/res_qi', hx - 470, top + 300, 120, 0, -40, top + 160],
        ['items/materials/ore_spirit_crystal', hx - 420, top + 40, 112, -8, 300, top - 260], ['items/swords/jian_t2_spirit_steel', hx + 640, top + 560, 130, 8, W + 40, top + 700], ['hub/cur_stone', hx - 620, top + 580, 92, -16, -40, top + 700],
        ['hub/cur_stone', hx + 250, top - 60, 70, 10, hx + 420, top - 330]];
    layer(10, cam, 1, () => {
      svg(glow(hx, base - h * .5, h * .78, '#FFD45A', .4 + .15 * pr), 1, { blend: 'screen' });
      grp(2, { tf: `translate(${hx}px,${base - h * .55}px) rotate(${(lt * 5).toFixed(2)}deg) translate(${-hx}px,${-(base - h * .55)}px)`, blend: 'screen' }, () => svg(rays(hx, base - h * .55, 24, 1100, '#FFE7A0', .2 + .1 * pr, 3), 1));
      put(CUT + 'f_meditate_cutout.png', { x: hx, y: base, h, z: 5, scale: 1 + .005 * Math.sin(lt * 2.4), filter: lift('rgba(255,225,160,.55)') });
      // the gains, one by one, each on a golden comet tail
      let tails = '';
      icons.forEach(([p, x, y, w, rot, sx0, sy0], i) => {
        const ta = ev.gains[Math.min(i, ev.gains.length - 1)], a = lt - (ta - .45); if (a < 0) return;
        const q = EZ.out(a / .45), mxp = (sx0 + x) / 2 + (y - sy0) * .18, myp = (sy0 + y) / 2 - (x - sx0) * .1;
        const Q2 = (u) => [(1 - u) ** 2 * sx0 + 2 * (1 - u) * u * mxp + u * u * x, (1 - u) ** 2 * sy0 + 2 * (1 - u) * u * myp + u * u * y];
        const [cx, cy] = Q2(q), pts = []; for (let k = 0; k <= 14; k++) pts.push(Q2(Math.max(0, q - .55 + k * .55 / 14)));
        const fade = a > .45 ? Math.max(0, 1 - (a - .45) / .5) : 1, gg = id('st');
        if (fade > 0) tails += `<defs><linearGradient id="${gg}" x1="${pts[0][0]}" y1="${pts[0][1]}" x2="${cx}" y2="${cy}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFC850" stop-opacity="0"/><stop offset=".6" stop-color="#FFC850" stop-opacity=".7"/><stop offset="1" stop-color="#FFF6C8" stop-opacity="1"/></linearGradient>
          <filter id="${gg}f"><feGaussianBlur stdDeviation="6"/></filter></defs><g opacity="${fade.toFixed(3)}">
          <polyline points="${pts.map((pt) => pt[0].toFixed(0) + ',' + pt[1].toFixed(0)).join(' ')}" fill="none" stroke="url(#${gg})" stroke-width="${(w * .42).toFixed(1)}" stroke-linecap="round" stroke-linejoin="round" filter="url(#${gg}f)"/>
          <polyline points="${pts.map((pt) => pt[0].toFixed(0) + ',' + pt[1].toFixed(0)).join(' ')}" fill="none" stroke="url(#${gg})" stroke-width="${(w * .08).toFixed(1)}" stroke-linecap="round"/></g>`;
        const land = a - .45, sc = land < 0 ? .7 + .3 * q : land < .15 ? lerp(1.25, 1, EZ.out(land / .15)) : 1;
        put(UI + p + '.svg', { x: cx, y: cy + (land > 0 ? 6 * Math.sin(lt * 3 + i) : 0), w: w * sc, ax: .5, ay: .5, rot, z: 35, filter: 'drop-shadow(0 0 20px rgba(255,220,120,.85)) drop-shadow(0 6px 6px rgba(20,8,4,.4))' });
        if (land >= 0 && land < .4) ringBurst(x, y, w * .3, w * 1.1, lt, ta, 34, 4, .4);
      });
      svg(tails + motesA(70, hx - 800, top - 100, hx + 800, base, 62, lt, { vy: -50, size: 1 }), 33, { blend: 'screen' });
      // the totals count up as the gains land
      const landed = ev.gains.filter((t) => lt >= t).length, f = EZ.out(landed / ev.gains.length);
      if (landed > 0) {
        const ia = icons[0], ib = icons[2];
        const s1 = '+' + (52.6 * f).toFixed(1) + 'K', s2 = '+' + (1.2 * f).toFixed(1) + 'M Qi';
        grp(70, { op: EZ.out(kk(lt, ev.gains[0], .25)) }, () => svg(num(s1, ia[1] + (VERT ? -80 : 30), ia[2] - 90, 70, '#FFFFFF', 0) + num(s2, ib[1] + (VERT ? 60 : -10), ib[2] - 100, 58, '#9AE8FF', 0), 1));
      }
    });
  },
  ui(lt, ev) {
    if (!VERT) { inkBottom(905, { seed: 17 }); plateA('EVEN WHILE YOU SLEEP', '闭关', 960, 990, 980, lt, ev.plate, ev.seal, { k: .72 }); }
    else { veilTop(620, .55); svg(display('GROW STRONGER', 495, 240, 118, { face: 'gold', maxW: 850 }).s, 90); plateA('EVEN WHILE YOU SLEEP', '闭关', 495, 430, 870, lt, ev.plate, ev.seal, { k: .68, z: 92 }); }
  },
};

// ---------------------------------------------------------------- P18 · END CARD
SH.P18 = {
  scene(lt, ev) {
    const play = Q.get('cta') === 'play';
    const ix = VERT ? 560 : 1200, iy = VERT ? 330 : 250, is = VERT ? 280 : 250;
    const g = id('ec');
    svg(`<defs><radialGradient id="${g}" cx="${VERT ? W / 2 : 1180}" cy="${VERT ? 520 : 330}" r="${Math.max(W, H) * .8}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#5A2A3A"/><stop offset=".4" stop-color="#2A1220"/><stop offset="1" stop-color="#0A0408"/></radialGradient></defs>
      <rect width="${W}" height="${H}" fill="url(#${g})"/>`, 0);
    const lit = EZ.sm(kk(lt, ev.icon - .1, .5));
    grp(1, { tf: `translate(${ix}px,${iy}px) rotate(${(lt * 4).toFixed(2)}deg) translate(${-ix}px,${-iy}px)`, blend: 'screen', op: .35 + .65 * lit }, () => svg(rays(ix, iy, 30, 1500, '#FFE7A0', .3, 41, .045), 1));
    svg(glow(ix, iy, 700, '#FFC850', .25 + .2 * lit) + motesA(80, 0, 0, W, H, 181, lt, { vy: -40, vx: 6, size: .9 }), 2, { blend: 'screen' });
    inkBottom(VERT ? 1500 : 930, { seed: 18, z: 3 });
    // Lin Yue drifts in from the left
    const hp = EZ.out(kk(lt, 0, .8));
    grp(5, { tf: `translate(${(-140 * (1 - hp)).toFixed(1)}px,${(4 * Math.sin(lt * 1.6)).toFixed(1)}px)`, op: clamp(lt / .35) }, () => {
      if (VERT) fadeFeet(put(HERO + 'f_stand_cutout.png', { x: 495, y: 1560, h: 820, z: 1, filter: lift('rgba(255,215,130,.5)') }));
      else put(HERO + 'f_stand_cutout.png', { x: 390, y: 1130, h: 1060, z: 1, filter: lift('rgba(255,215,130,.5)') });
    });
    // icon B stamps in with its gold ring; the ring then keeps turning and breathing
    const ia = lt - ev.icon;
    if (ia >= 0) {
      const k = stampK(ia * 1000), br = 1 + .025 * Math.sin(lt * 2.6);
      svg(ring(ix, iy, is * .72 * br, '#FFD678', 6, .9 * k.o) + ring(ix, iy, is * .95 * br, '#FFD678', 3, .45 * k.o) + glow(ix, iy, is, '#FFC850', .6 * k.o)
        + `<g transform="rotate(${(lt * 40).toFixed(1)} ${ix} ${iy})" opacity="${k.o.toFixed(3)}"><circle cx="${ix}" cy="${iy}" r="${is * .83}" fill="none" stroke="#FFF6C8" stroke-width="5" stroke-dasharray="${is * .5} ${is * 1.2}" stroke-linecap="round"/></g>`
        + `<g transform="rotate(${(-lt * 25).toFixed(1)} ${ix} ${iy})" opacity="${(.7 * k.o).toFixed(3)}"><circle cx="${ix}" cy="${iy}" r="${is * 1.05}" fill="none" stroke="#FFE7A0" stroke-width="2.5" stroke-dasharray="4 18" stroke-linecap="round"/></g>`, 8, { blend: 'screen' });
      ringBurst(ix, iy, is * .5, is * 2.2, lt, ev.icon + .15, 8, 8, .8);
      put(STORE + 'icon_512.png', { x: ix, y: iy, w: is, ax: .5, ay: .5, z: 9, scale: k.s, opacity: k.o, filter: 'drop-shadow(0 12px 16px rgba(0,0,0,.6))' });
    }
    // the title: 修仙 seal and "Idle Cultivation", the tagline, the CTA plate and the badge
    const ty = VERT ? 610 : 545, tcx = VERT ? 495 : 1310;
    const t = display('Idle Cultivation', tcx, ty, VERT ? 128 : 140, { face: 'gold', maxW: VERT ? 840 : 980 }), fs = t.fs;
    const tp = kk(lt, ev.title, .35);
    if (tp > 0) {
      const sc = lerp(1.14, 1, EZ.out(tp)), oy = ty - fs * .35;
      grp(12, { tf: `translate(${tcx}px,${oy}px) scale(${sc.toFixed(4)}) translate(${-tcx}px,${-oy}px)`, op: clamp(tp * 1.6), filter: tp < .98 ? `blur(${(6 * (1 - EZ.out(tp))).toFixed(2)}px)` : '' }, () => svg(t.s, 1));
      // a sheen sweeps across the title once it has landed
      const sh = kk(lt, ev.title + .7, .8);
      if (sh > 0 && sh < 1) { const tw = measure('Idle Cultivation', fs), x0 = tcx - tw / 2 - 200 + (tw + 400) * EZ.io(sh), cid = id('sc');
        svg(`<defs><clipPath id="${cid}"><path d="M${x0} ${ty - fs} l90 0 l-90 ${fs * 1.3} l-90 0Z"/></clipPath></defs><g clip-path="url(#${cid})">${display('Idle Cultivation', tcx, ty, fs, { face: 'cream', maxW: 99999 }).s}</g>`, 13, { blend: 'screen', opacity: .75 }); }
    }
    const tw = measure('Idle Cultivation', fs);
    const sx = VERT ? 175 : tcx - tw / 2 - 150, sy = VERT ? iy : ty - fs * .32;
    if (lt >= ev.seal) svg(glow(sx, sy, 140, '#FFC850', .45 * clamp((lt - ev.seal) / .3)), 13, { blend: 'screen' });
    sealA('修仙', sx, sy, 150, -6, 14, lt, ev.seal, { glowCol: 'rgba(255,190,90,.6)', ringR: 1.5 });
    textIn(12, kk(lt, ev.tag, .4), () => svg(display('BECOME THE STRONGEST AGAIN', VERT ? 495 : tcx - 40, ty + (VERT ? 104 : 112), VERT ? 54 : 58, { face: 'cream', maxW: VERT ? 840 : 1100, stroke: .22 }).s, 1));
    const cy = VERT ? 1300 : 790, ccx = VERT ? 495 : 1230;
    if (lt >= ev.cta) svg(glow(ccx, cy, (VERT ? 520 : 560) * (1 + .04 * Math.sin(lt * 3)), '#FFC850', .22 * clamp((lt - ev.cta) / .4)), 19, { blend: 'screen' });
    plateA(play ? 'PLAY FREE NOW' : 'PRE-REGISTER NOW', '启程', ccx, cy, VERT ? 840 : 860, lt, ev.cta, ev.cta + .15, { k: VERT ? .74 : .72, z: 20 });
    textIn(25, kk(lt, ev.badge, .35), () => badge(ccx, cy + (VERT ? 156 : 165), VERT ? 104 : 112, 1), { dy: 18, blur: 4 }); // the official badge (lib.js badge())
  },
};
