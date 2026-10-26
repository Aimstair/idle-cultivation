// node tools/store/capture.js [name ...]  ->  tools/store/captures/<name>.png (1170 x 2532: the 390 x 844 stage at 3x)
// Serves game/build/web itself (a throwaway node server on a free port, closed at the end: no stray
// http.server processes), opens each dev board state with Lin Yue (`&female=1`, controller.dart) and
// screenshots it. Build first: `flutter build web --profile -t lib/main_dev.dart` in game/.
const path = require('path');
const fs = require('fs');
const http = require('http');
const puppeteer = require(path.join(__dirname, '..', 'export', 'node_modules', 'puppeteer-core'));

const root = path.resolve(__dirname, '..', '..');
const web = path.join(root, 'game', 'build', 'web');
const outDir = path.join(__dirname, 'captures');

// name -> query (board states: game/README.md; fxAt holds the boss entrance / toasts at that second)
const shots = {
  hub: 'board=F01',
  train: 'board=F02',
  realmup: 'board=F06',
  battle: 'board=F10',
  // battle_vfx.png (screenshot 3) is one frame of `board=F10&live=1` picked by hand from a burst of
  // shots taken ~0.5 s apart: the one with Flying Sword in flight (the fight is live, so frames differ)
  boss: 'board=F10B&fxAt=2.6',
  boss2: 'board=F10B&fxAt=1.6', // the silhouette beat of the boss entrance (screenshot 4)
  world: 'board=F12',
  region: 'board=F13',
  stage: 'board=F15',
  offline: 'board=F61',
  forge: 'board=F43',
};

const types = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm',
  '.png': 'image/png', '.webp': 'image/webp', '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.ttf': 'font/ttf', '.otf': 'font/otf',
  '.ogg': 'audio/ogg', '.wav': 'audio/wav', '.css': 'text/css', '.bin': 'application/octet-stream', '.frag': 'text/plain' };

(async () => {
  const want = process.argv.slice(2);
  const list = Object.entries(shots).filter(([n]) => !want.length || want.includes(n));
  const server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p.endsWith('/')) p += 'index.html';
    const f = path.join(web, p);
    if (!f.startsWith(web) || !fs.existsSync(f)) { res.writeHead(404); return res.end(); }
    res.writeHead(200, { 'Content-Type': types[path.extname(f)] || 'application/octet-stream' });
    fs.createReadStream(f).pipe(res);
  });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const base = `http://127.0.0.1:${server.address().port}`;
  console.log('serving', web, 'at', base);
  fs.mkdirSync(outDir, { recursive: true });
  const browser = await puppeteer.launch({
    executablePath: process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe',
    headless: 'new',
    args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'],
  });
  try {
    for (const [name, query] of list) {
      const page = await browser.newPage();
      await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 3 });
      await page.goto(`${base}/?${query}&female=1`, { waitUntil: 'networkidle0', timeout: 120000 });
      await new Promise((r) => setTimeout(r, +(process.env.WAIT || 9000)));
      await page.screenshot({ path: path.join(outDir, `${name}.png`) });
      console.log('shot', name, query);
      await page.close();
    }
  } finally {
    await browser.close();
    server.close();
  }
})();
