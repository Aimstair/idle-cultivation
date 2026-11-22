// node tools/store/render.js [filter...]  ->  store/play/ (Google Play store art, plan: ~/.claude/plans/when-i-try-to-spicy-snail.md)
//   icon_variants/A.png B.png C.png   512 x 512, 32-bit (tools/store/icon.html?v=)
//   feature_1024x500.png              1024 x 500, opaque (feature.html)
//   screens/01.png ... 06.png         1080 x 1920, opaque 24-bit (screen.html?n=)
//   screens_v2/01.png ... 06.png      1080 x 1920, opaque 24-bit, set 2 "illustrated key art" (scene.html?n=)
//   screens_v3/01.png ... 08.png      1920 x 1080 landscape, opaque 24-bit, set 3 "framed gameplay" (promo.html?n=)
//   launcher_B_bare.png               1024 x 1024, the chosen icon (B) without the seal: the source of
//                                     the launcher and web icons (tools/store/launcher.py)
// Filters match the output path (e.g. `node tools/store/render.js screens/03 icon`, `screens_v2`). Pages wait for
// body[data-ready]. Opaque outputs are flattened to RGB with Pillow (`py`), since Play rejects alpha in
// screenshots. Uses puppeteer-core from tools/export (npm install there once).
const path = require('path');
const fs = require('fs');
const { execFileSync } = require('child_process');
const puppeteer = require(path.join(__dirname, '..', 'export', 'node_modules', 'puppeteer-core'));

const root = path.resolve(__dirname, '..', '..');
const out = path.join(root, 'store', 'play');
const page = (f) => 'file:///' + path.join(__dirname, f).replace(/\\/g, '/');

const jobs = [
  ...['A', 'B', 'C'].map((v) => ({ url: `${page('icon.html')}?v=${v}`, w: 512, h: 512, file: `icon_variants/${v}.png`, alpha: true })),
  { url: page('feature.html'), w: 1024, h: 500, file: 'feature_1024x500.png' },
  ...[1, 2, 3, 4, 5, 6].map((n) => ({ url: `${page('screen.html')}?n=${n}`, w: 1080, h: 1920, file: `screens/0${n}.png` })),
  ...[1, 2, 3, 4, 5, 6].map((n) => ({ url: `${page('scene.html')}?n=${n}`, w: 1080, h: 1920, file: `screens_v2/0${n}.png` })),
  ...[1, 2, 3, 4, 5, 6, 7, 8].map((n) => ({ url: `${page('promo.html')}?n=${n}`, w: 1920, h: 1080, file: `screens_v3/0${n}.png` })),
  { url: `${page('icon.html')}?v=B&bare=1`, w: 512, h: 512, scale: 2, file: 'launcher_B_bare.png', alpha: true },
];

(async () => {
  const filters = process.argv.slice(2);
  const todo = jobs.filter((j) => !filters.length || filters.some((f) => j.file.includes(f)));
  const browser = await puppeteer.launch({
    executablePath: process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe',
    headless: 'new',
    args: ['--allow-file-access-from-files', '--force-color-profile=srgb', '--hide-scrollbars'],
  });
  const tab = await browser.newPage();
  const flatten = [], rgba = [];
  for (const j of todo) {
    await tab.setViewport({ width: j.w, height: j.h, deviceScaleFactor: j.scale || 1 });
    await tab.goto(j.url, { waitUntil: 'load' });
    await tab.waitForSelector('body[data-ready]', { timeout: 30000 });
    await new Promise((r) => setTimeout(r, 150));
    const file = path.join(out, j.file);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await tab.screenshot({ path: file, omitBackground: !!j.alpha, clip: { x: 0, y: 0, width: j.w, height: j.h } });
    (j.alpha ? rgba : flatten).push(file);
    console.log('wrote', path.relative(root, file), `${j.w}x${j.h}`);
  }
  await browser.close();
  if (flatten.length) {
    // RGBA -> RGB (opaque pages; Play: screenshots without alpha), optimised
    const py = 'import sys\nfrom PIL import Image\nfor f in sys.argv[1:]:\n  im = Image.open(f)\n  if im.mode != "RGB": im = im.convert("RGB")\n  im.save(f, optimize=True)\n';
    execFileSync('py', ['-c', py, ...flatten], { stdio: 'inherit' });
  }
  if (rgba.length) {
    // the Play icon spec asks for a 32-bit PNG: keep (opaque) alpha even when Chrome wrote RGB
    const py = 'import sys\nfrom PIL import Image\nfor f in sys.argv[1:]:\n  Image.open(f).convert("RGBA").save(f, optimize=True)\n';
    execFileSync('py', ['-c', py, ...rgba], { stdio: 'inherit' });
  }
})();
