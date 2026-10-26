// The 9:16 key frames (1080 x 1920) for TikTok / Reels / Shorts / ads: the hook, "But I remember everything",
// the breakthrough, the boss, grow, and the end card. Same beats as the 16:9 panels, the characters stacked
// vertically; every line of text sits in the top third (y 130-640), clear of the platform UI (the bottom 20% and
// the right action column, see safeOverlay in lib.js); the end card's CTA sits above the bottom 20%.

/** A top veil so the top-third text reads over any scene. */
function topVeil(h = 760, op = .78) { const g = id('tv');
  svg(`<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="${h}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#0E070B" stop-opacity="${op}"/><stop offset=".55" stop-color="#0E070B" stop-opacity="${op * .55}"/><stop offset="1" stop-color="#0E070B" stop-opacity="0"/></linearGradient></defs><rect width="${W}" height="${h}" fill="url(#${g})"/>`, 84); }

const V916 = {
  2() { // HOOK: the strongest under heaven, close
    pastSky(540, 900, { burst: 1900 });
    pastHero(500, 1900, 1480, { z: 30 });
    swordOfLight(850, 1600, 1150, 16, 27);
    svg(motes(70, 0, 300, W, 1800, 7, '#FFD45A', '#FFF6C8', 1.3) + streaks(36, 0, 300, W, H, -90, 180, '#FFF2C0', .35, 4, 3), 40, { blend: 'screen' });
    topVeil(820, .7);
    [...'天下第一'].forEach((ch, i) => calligraphy(ch, 180 + i * 210, 300, 190, { z: 86 }));
    svg(display('“Once, I stood above all', 495, 500, 70, { face: 'cream', maxW: 840 }).s + display('under heaven…”', 495, 590, 70, { face: 'cream', maxW: 840 }).s, 88);
    placeholder(['Past-life self = Golden Core pose, gold grade', 'Aura, sword of light: SVG'], { bottom: true, y: 420, x: 40 });
  },
  6() { // "BUT I REMEMBER EVERYTHING."
    ground('ground00a_humble_hut', { s: 3.2, ox: -60, oy: -180, filter: 'blur(7px) brightness(.88)' });
    svg(`<rect width="${W}" height="${H}" fill="#281410" opacity=".22"/>`, 2);
    const x = 540, h = 1448, w = 777, top = 600;
    svg(glow(x + 120, top + 380, 560, '#FFE2AA', .45), 20, { blend: 'screen' });
    put(HERO + 'f_mortal_stand_cutout.png', { x, y: top + h, h, z: 30, filter: 'drop-shadow(0 0 10px rgba(255,226,170,.6)) drop-shadow(0 30px 40px rgba(30,14,8,.5))' });
    const ex = x - w / 2 + .79 * w, ey = top + .275 * h;
    svg(glow(ex, ey, 50, '#FFF6C8', .9) + `<path d="M${ex} ${ey - 44} L${ex + 5} ${ey - 5} L${ex + 44} ${ey} L${ex + 5} ${ey + 5} L${ex} ${ey + 44} L${ex - 5} ${ey + 5} L${ex - 44} ${ey} L${ex - 5} ${ey - 5}Z" fill="#FFFFFF"/>`
      + motes(40, 0, 200, W, 1500, 61, '#FFD45A', '#FFF6C8', .9), 40, { blend: 'screen' });
    topVeil(700, .55);
    svg(display('“But I remember', 495, 330, 118, { face: 'gold', maxW: 850 }).s + display('everything.”', 495, 470, 118, { face: 'gold', maxW: 850 }).s, 88);
    placeholder(['Needs: a mortal close-up with a confident smirk', '(new hero art); now: mortal stand + an SVG eye glint'], { bottom: true, y: 420, x: 40 });
  },
  10() { // BREAKTHROUGH: 金丹 stamps over the risen Golden Core cultivator
    pic(BG + 'grounds/ground06_thunderstruck_summit.svg', { x: -170, y: -560, w: 390 * 3.2, h: 844 * 3.2, flip: true });
    svg(`<rect width="${W}" height="${H}" fill="#1A0A2E" opacity=".3"/>`, 1);
    const vx = 540, vy = 560;
    svg(glow(vx, vy, 640, '#8A5AE8', .55, .45) + [600, 460, 330, 210].map((rx, i) => `<ellipse cx="${vx}" cy="${vy}" rx="${rx}" ry="${rx * .22}" fill="none" stroke="${i % 2 ? '#C8A8FF' : '#7A4AE0'}" stroke-width="${8 - i}" opacity="${.35 + i * .1}" stroke-dasharray="${rx * .9} ${rx * .35}" transform="rotate(${i * 9 - 6} ${vx} ${vy})"/>`).join(''), 5, { blend: 'screen' });
    svg(`<defs><linearGradient id="beam" x1="0" y1="${vy}" x2="0" y2="1700" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#FFF6C8" stop-opacity=".95"/><stop offset=".6" stop-color="#FFD45A" stop-opacity=".5"/><stop offset="1" stop-color="#FFB030" stop-opacity="0"/></linearGradient>
      <filter id="bb" x="-50%" y="-10%" width="200%" height="120%"><feGaussianBlur stdDeviation="22"/></filter></defs>
      <path d="M${vx - 80} ${vy} L${vx + 80} ${vy} L${vx + 380} 1750 L${vx - 380} 1750Z" fill="url(#beam)" filter="url(#bb)"/>` + rays(540, 1100, 30, 1300, '#FFE7A0', .3, 9) + glow(540, 1100, 620, '#FFC850', .5), 8, { blend: 'screen' });
    svg(bolt(vx - 120, vy + 20, 60, 1500, 5, { jag: 80, w: 9 }) + bolt(vx + 140, vy + 20, 1040, 1450, 13, { jag: 80, w: 9, forks: 2 }), 9, { blend: 'screen' });
    put(HERO + 'f_golden_core_cutout.png', { x: 540, y: 1840, h: 1100, z: 30, filter: lift('rgba(255,215,120,.6)') });
    svg(shards(540, 1150, 26, 560, 29, { size: .8, paper: 0 }) + glow(535, 1840 - 1100 * .63, 140, '#FFF2B0', .95) + glow(535, 1840 - 1100 * .63, 46, '#FFFFFF', .9) + motes(60, 0, 600, W, 1800, 22), 40, { blend: 'screen' });
    topVeil(700, .6);
    plate('BREAK THROUGH', '突破', 495, 220, 860, { k: .74, z: 92 });
    ['开脉', '凝气', '气海', '筑基'].forEach((hz, i) => seal(hz, 135 + i * 150, 460, 120, i % 2 ? 6 : -6, 90, { glowCol: 'rgba(255,200,90,.3)' }));
    svg(ring(805, 470, 160, '#FFD678', 5, .85) + ring(805, 470, 215, '#FFD678', 3, .4) + glow(805, 470, 240, '#FFC850', .55), 89, { blend: 'screen' });
    seal('金丹', 805, 470, 210, -6, 91, { glowCol: 'rgba(255,200,90,.85)' });
  },
  14() { // BOSS: the Thunder Hawk in colour, its name plate, the 首領 seal
    bossStage({ s: 1920 / 560, ox: -900, oy: 0 });
    inkBand(560, 1520, { z: 12, seed: 3 });
    bossHawk({ x: 470, y: 1330, h: 760, phase: 'colour' });
    bossPlate(470, 1340, .95);
    topVeil(620, .5);
    svg(display('DEFEAT LEGENDARY', 495, 300, 112, { face: 'gold', maxW: 850 }).s + display('BOSSES', 495, 440, 140, { face: 'gold', maxW: 850 }).s, 90);
  },
  17() { // GROW: the moon arcs to the sun over her meditation, gains pour in
    sleepScene({ hx: 520, base: 1500, h: 820 });
    topVeil(620, .55);
    svg(display('GROW STRONGER', 495, 240, 118, { face: 'gold', maxW: 850 }).s, 90);
    plate('EVEN WHILE YOU SLEEP', '闭关', 495, 430, 870, { k: .68, z: 92 });
  },
  18() { // END CARD
    endCard();
  },
};
