// Renders a local HTML page to a full-page PNG: node tools/export/shot_page.js <in.html> <out.png> [width]
const puppeteer = require('puppeteer-core');
const path = require('path');
(async () => {
  const [inp, out, w] = process.argv.slice(2);
  const b = await puppeteer.launch({ executablePath: process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe' });
  const p = await b.newPage();
  await p.setViewport({ width: +(w || 1500), height: 900, deviceScaleFactor: 2 });
  await p.goto('file:///' + path.resolve(inp).split(path.sep).join('/'), { waitUntil: 'networkidle0' });
  await p.evaluate(() => document.fonts.ready);
  await p.screenshot({ path: out, fullPage: true });
  await b.close();
})();
