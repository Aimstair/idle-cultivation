// node tools/export/brand.js  -> the launch seal PNGs from art/ui/brand/seal.html (board F00 · Launch):
//   game/splash/splash_seal.png       Android < 12 splash image (4x: a 100 dp seal on a 140 dp square)
//   game/splash/splash_android12.png  Android 12+ splash icon (1152 px = 288 dp, the seal 100 dp in the centre)
//   game/web/splash/seal.png          the web splash's seal face (3x of 100 css px; the page rotates it)
// Then `dart run flutter_native_splash:create` in game/ (config: game/flutter_native_splash.yaml).
const path = require('path');
const fs = require('fs');
const puppeteer = require('puppeteer-core');

const root = path.resolve(__dirname, '..', '..');
const src = 'file:///' + path.join(root, 'art', 'ui', 'brand', 'seal.html').replace(/\\/g, '/');
const shots = [
  { out: 'game/splash/splash_seal.png', mode: 'native', css: 140, dpr: 4 },
  { out: 'game/splash/splash_android12.png', mode: 'native', css: 288, dpr: 4 },
  { out: 'game/web/splash/seal.png', mode: 'face', css: 100, dpr: 3 },
];

(async () => {
  const browser = await puppeteer.launch({
    executablePath: process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe',
    headless: 'new',
    args: ['--allow-file-access-from-files'],
  });
  const page = await browser.newPage();
  for (const s of shots) {
    await page.setViewport({ width: s.css, height: s.css, deviceScaleFactor: s.dpr });
    await page.goto(`${src}?mode=${s.mode}`, { waitUntil: 'load' });
    await page.evaluate(() => document.fonts.ready);
    const file = path.join(root, s.out);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await page.screenshot({ path: file, omitBackground: true });
    console.log('wrote', s.out, `${s.css * s.dpr} px`);
  }
  await browser.close();
})();
