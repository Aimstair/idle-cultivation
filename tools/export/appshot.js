// node tools/export/appshot.js <baseUrl> <outDir> F01 F10 ...  -> <outDir>/app_<board>.png (390x844 @2x, ?board= dev states)
const puppeteer = require('puppeteer-core');
(async () => {
  const [base, out, ...demos] = process.argv.slice(2);
  const browser = await puppeteer.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe', headless: 'new',
    args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const page = await browser.newPage();
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 2 });
  for (const d of demos) {
    await page.goto(`${base}/?board=${d}`, { waitUntil: 'networkidle0', timeout: 90000 });
    await new Promise((r) => setTimeout(r, 6000));
    await page.screenshot({ path: `${out}/app_${d}.png` });
    console.log('shot', d);
  }
  await browser.close();
})();
