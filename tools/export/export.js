// SVG -> PNG for the Flutter app, rendered in headless Chrome so blur filters, masks and
// gradients bake exactly as designed (Flutter never has to draw an SVG).
//
//   node tools/export/export.js [--scales 1,2,3] [--force] [glob-ish filters...]
//
// Every art/**/*.svg becomes game/assets/art/<same path>.png at 1x (the SVG's viewBox size),
// plus 2.0x/ and 3.0x/ variants beside it (Flutter picks the one matching the screen density).
// Unchanged files are skipped (output newer than the SVG). Filters match path substrings,
// e.g. `node tools/export/export.js ui/hub vfx/arts`.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer-core');

const ROOT = path.resolve(__dirname, '..', '..');
const SRC = path.join(ROOT, 'art');
const OUT = path.join(ROOT, 'game', 'assets', 'art');
const TMP = path.join(require('os').tmpdir(), 'ic_export_page.html');
const SKIP = ['_inbox', '_review', 'masters', 'monsters', 'pets'];   // painted PNG art is handled by build_assets.py
const CHROMES = [process.env.CHROME_PATH, 'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].filter(Boolean);

const args = process.argv.slice(2);
const force = args.includes('--force');
const si = args.indexOf('--scales');
const scales = si >= 0 ? args[si + 1].split(',').map(Number) : [1, 2, 3];
const filters = args.filter((a, i) => !a.startsWith('--') && args[i - 1] !== '--scales');

function walk(dir, out = []) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) { if (!SKIP.includes(e.name)) walk(p, out); }
    else if (e.name.endsWith('.svg')) out.push(p);
  }
  return out;
}

function logicalSize(svg) {
  const head = fs.readFileSync(svg, 'utf8').slice(0, 3000);
  const vb = head.match(/viewBox="\s*[-\d.]+[\s,]+[-\d.]+[\s,]+([\d.]+)[\s,]+([\d.]+)/);
  if (vb) return [parseFloat(vb[1]), parseFloat(vb[2])];
  const w = head.match(/\swidth="([\d.]+)/), h = head.match(/\sheight="([\d.]+)/);
  return [parseFloat(w[1]), parseFloat(h[1])];
}

function outPath(rel, scale) {
  const dir = path.join(OUT, path.dirname(rel));
  const name = path.basename(rel, '.svg') + '.png';
  return scale === 1 ? path.join(dir, name) : path.join(dir, `${scale.toFixed(1)}x`, name);
}

(async () => {
  const exe = CHROMES.find((c) => fs.existsSync(c));
  if (!exe) { console.error('Chrome or Edge not found: set CHROME_PATH'); process.exit(1); }
  let files = walk(SRC);
  if (filters.length) files = files.filter((f) => filters.some((q) => f.split(path.sep).join('/').includes(q)));
  const browser = await puppeteer.launch({ executablePath: exe, headless: 'new', args: ['--allow-file-access-from-files'] });
  const page = await browser.newPage();
  let made = 0, skipped = 0, bytes = 0;
  for (const svg of files) {
    const rel = path.relative(SRC, svg);
    const [w, h] = logicalSize(svg);
    const mtime = fs.statSync(svg).mtimeMs;
    for (const s of scales) {
      const out = outPath(rel, s);
      if (!force && fs.existsSync(out) && fs.statSync(out).mtimeMs > mtime) { skipped++; continue; }
      fs.mkdirSync(path.dirname(out), { recursive: true });
      await page.setViewport({ width: Math.ceil(w), height: Math.ceil(h), deviceScaleFactor: s });
      const uri = 'file:///' + svg.split(path.sep).join('/');
      fs.writeFileSync(TMP, `<html><body style="margin:0;background:transparent"><img id="i" src="${uri}" style="display:block;width:${w}px;height:${h}px"></body></html>`);
      await page.goto('file:///' + TMP.split(path.sep).join('/'), { waitUntil: 'load' });
      const ok = await page.evaluate(() => { const i = document.getElementById('i'); return i.complete && i.naturalWidth > 0; });
      if (!ok) { console.error('  ! failed to load', rel); continue; }
      await page.screenshot({ path: out, omitBackground: true, clip: { x: 0, y: 0, width: w, height: h } });
      bytes += fs.statSync(out).size; made++;
    }
  }
  await browser.close();
  console.log(`${files.length} SVGs · ${made} PNGs written (${(bytes / 1e6).toFixed(1)} MB) · ${skipped} up to date`);
})();
