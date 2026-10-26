// node tools/trailer/render.js [filter...]  ->  store/trailer/storyboard/
//   panels/P01.png ... P18.png        1920 x 1080 key frames of the 30 s hero cut (panel.html?n=)
//   panels/P18_play_free.png          the launch end card (panel.html?n=18&cta=play)
//   panels_9x16/Pnn.png, Pnn_safe.png 1080 x 1920 versions of the key panels (&v=916), and with the safe zones
//   storyboard_sheet.png              the printable contact sheet (sheet.html)
//   storyboard.html                   the full board, written from shots.js (no render needed)
// Filters match the output path (`node tools/trailer/render.js panels/P0 sheet`). &clean=1 hides the placeholder
// tags. Animation later: each panel takes &t=0..1 (its moment inside the shot), so a frame sequence is a loop
// over t. Pages wait for body[data-ready]. Outputs are flattened to RGB with Pillow (`py`). Uses puppeteer-core
// from tools/export (npm install there once).
const path = require('path');
const fs = require('fs');
const { execFileSync } = require('child_process');
const puppeteer = require(path.join(__dirname, '..', 'export', 'node_modules', 'puppeteer-core'));
const { SHOTS, V_PANELS, writeBoard } = require('./shots.js');

const root = path.resolve(__dirname, '..', '..');
const out = path.join(root, 'store', 'trailer', 'storyboard');
const page = (f) => 'file:///' + path.join(__dirname, f).replace(/\\/g, '/');
const pad = (n) => String(n).padStart(2, '0');

const jobs = [
  ...SHOTS.map((s) => ({ url: `${page('panel.html')}?n=${s.n}`, w: 1920, h: 1080, file: `panels/P${pad(s.n)}.png` })),
  { url: `${page('panel.html')}?n=18&cta=play`, w: 1920, h: 1080, file: 'panels/P18_play_free.png' },
  ...V_PANELS.flatMap((n) => [
    { url: `${page('panel.html')}?n=${n}&v=916`, w: 1080, h: 1920, file: `panels_9x16/P${pad(n)}.png` },
    { url: `${page('panel.html')}?n=${n}&v=916&safe=1`, w: 1080, h: 1920, file: `panels_9x16/P${pad(n)}_safe.png` }]),
  { url: `${page('panel.html')}?n=18&v=916&cta=play`, w: 1080, h: 1920, file: 'panels_9x16/P18_play_free.png' },
  { url: `${page('panel.html')}?n=18&v=916&cta=play&safe=1`, w: 1080, h: 1920, file: 'panels_9x16/P18_play_free_safe.png' },
  { url: page('sheet.html'), w: 2480, h: 3508, file: 'storyboard_sheet.png', after: true },
];

(async () => {
  const filters = process.argv.slice(2);
  const pick = (j) => !filters.length || filters.some((f) => j.file.includes(f));
  if (!filters.length || filters.some((f) => 'storyboard.html'.includes(f))) {
    fs.mkdirSync(out, { recursive: true });
    fs.writeFileSync(path.join(out, 'storyboard.html'), writeBoard());
    console.log('wrote store/trailer/storyboard/storyboard.html');
  }
  const todo = jobs.filter(pick);
  if (!todo.length) return;
  const browser = await puppeteer.launch({
    executablePath: process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe',
    headless: 'new',
    args: ['--allow-file-access-from-files', '--force-color-profile=srgb', '--hide-scrollbars'],
  });
  const tab = await browser.newPage();
  tab.on('console', (m) => { if (m.type() === 'error') console.log('  page:', m.text()); });
  tab.on('pageerror', (e) => console.log('  page error:', e.message));
  const files = [];
  for (const j of todo.sort((a, b) => !!a.after - !!b.after)) {
    await tab.setViewport({ width: j.w, height: j.h, deviceScaleFactor: 1 });
    await tab.goto(j.url, { waitUntil: 'load' });
    await tab.waitForSelector('body[data-ready]', { timeout: 60000 });
    await new Promise((r) => setTimeout(r, 150));
    const file = path.join(out, j.file);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await tab.screenshot({ path: file, clip: { x: 0, y: 0, width: j.w, height: j.h } });
    files.push(file);
    console.log('wrote', path.relative(root, file), `${j.w}x${j.h}`);
  }
  await browser.close();
  const py = 'import sys\nfrom PIL import Image\nfor f in sys.argv[1:]:\n  im = Image.open(f)\n  if im.mode != "RGB": im = im.convert("RGB")\n  im.save(f, optimize=True)\n';
  execFileSync('py', ['-c', py, ...files], { stdio: 'inherit' });
})();
