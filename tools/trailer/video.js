// Renders the animated trailer (store/trailer/video/README.md has the full recipe).
//
//   node tools/trailer/video.js cues                          the sound cues of both cuts -> _work/cues_<cut>.json
//   node tools/trailer/video.js frames <cut> <fmt> [opts]     frames -> mezzanine segments (_work/<name>/seg_*.mp4)
//        cut 30 | 15, fmt 16x9 | 9x16; --cta play (end card segment only, "Play free now"); --preview (every 3rd
//        frame at half size, 10 fps); --workers N (default 6; 2 on a 12 GB machine); --only end (just the end-card segment)
//   node tools/trailer/video.js mux <cut> <fmt> [--cta play] [--preview]   segments + the mixed WAV -> the MP4
//
// Frames come from tools/trailer/video.html?cut=..&v=916&clean=1 (renderAt(T), T = n / 30). Each worker is its own
// headless Chrome rendering a contiguous range of frames and piping PNGs into ffmpeg (x264 CRF 8, yuv444p), so no
// PNG sequence touches the disk. The end card is its own segment (from the cut's last shot), so the "Play free
// now" variant re-renders only that part. Needs ffmpeg (FFMPEG env or PATH; the WinGet Gyan build is found).
const path = require('path');
const fs = require('fs');
const { spawn, execFileSync } = require('child_process');
const puppeteer = require(path.join(__dirname, '..', 'export', 'node_modules', 'puppeteer-core'));
const { FPS, CUTS } = require('./timeline.js');

const ROOT = path.resolve(__dirname, '..', '..');
const OUT = path.join(ROOT, 'store', 'trailer', 'video');
const WORK = path.join(OUT, '_work');
const CHROME = process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
function findFfmpeg() {
  if (process.env.FFMPEG) return process.env.FFMPEG;
  const base = path.join(process.env.LOCALAPPDATA || '', 'Microsoft', 'WinGet', 'Packages');
  try {
    for (const d of fs.readdirSync(base).filter((x) => x.startsWith('Gyan.FFmpeg'))) {
      for (const e of fs.readdirSync(path.join(base, d))) { const f = path.join(base, d, e, 'bin', 'ffmpeg.exe'); if (fs.existsSync(f)) return f; }
    }
  } catch (e) { /* fall through */ }
  return 'ffmpeg';
}
const FFMPEG = findFfmpeg();
const args = process.argv.slice(2);
const flag = (k) => args.includes(k);
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : d; };

const nameOf = (cut, fmt, cta, preview) => `idle_cultivation_trailer_${cut}s_${fmt}${cta === 'play' ? '_playfree' : ''}${preview ? '_preview' : ''}`;
const segDir = (cut, fmt, preview) => path.join(WORK, `seg_${cut}_${fmt}${preview ? '_preview' : ''}`);

async function openPage(url, w, h) {
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: 'new', protocolTimeout: 120000,
    args: ['--allow-file-access-from-files', '--force-color-profile=srgb', '--hide-scrollbars', '--disable-gpu', '--disable-background-timer-throttling', '--disable-renderer-backgrounding'] });
  const page = await browser.newPage();
  page.on('pageerror', (e) => console.log('  page error:', e.message));
  page.on('console', (m) => { if (m.type() === 'error') console.log('  page:', m.text()); });
  await page.setViewport({ width: w, height: h, deviceScaleFactor: 1 });
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForSelector('body[data-ready]');
  return { browser, page };
}
async function closeBrowser(browser) {
  // browser.close() can hang on Windows after a long session: give it 5 s, then kill the process
  const proc = browser.process();
  await Promise.race([browser.close().catch(() => {}), new Promise((r) => setTimeout(r, 5000))]);
  try { if (proc && proc.exitCode == null) proc.kill('SIGKILL'); } catch (e) { /* already gone */ }
}
const withTimeout = (p, ms) => Promise.race([p, new Promise((_, rej) => setTimeout(() => rej(new Error('frame timeout')), ms))]);

async function worker(cut, fmt, cta, preview, f0, f1, file) {
  const vert = fmt === '9x16', w = vert ? 1080 : 1920, h = vert ? 1920 : 1080, step = preview ? 3 : 1, scale = preview ? .5 : 1;
  const url = 'file:///' + path.join(__dirname, 'video.html').split(path.sep).join('/') + `?cut=${cut}&clean=1${vert ? '&v=916' : ''}${cta === 'play' ? '&cta=play' : ''}`;
  const ff = spawn(FFMPEG, ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(FPS / step), '-c:v', 'png', '-i', '-',
    '-vf', 'scale=out_color_matrix=bt709:out_range=tv,format=yuv444p', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', preview ? '18' : '8',
    '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', '-r', String(FPS / step), file], { stdio: ['pipe', 'inherit', 'inherit'] });
  const done = new Promise((res, rej) => ff.on('close', (c) => (c ? rej(new Error('ffmpeg ' + c)) : res())));
  let s = await openPage(url, w, h), since = 0;
  for (let n = f0; n < f1; n += step) {
    let buf = null;
    for (let tries = 0; !buf; tries++) {
      try {
        if (since >= 150) { await closeBrowser(s.browser); s = await openPage(url, w, h); since = 0; } // a fresh Chrome now and then
        buf = await withTimeout((async () => {
          await s.page.evaluate((t) => window.renderAt(t), n / FPS);
          return s.page.screenshot({ type: 'png', optimizeForSpeed: true, clip: { x: 0, y: 0, width: w, height: h, scale } });
        })(), 90000);
      } catch (e) {
        if (tries >= 3) throw e;
        console.log(`  frame ${n}: ${e.message.split('\n')[0]}; restarting Chrome (try ${tries + 2})`);
        await closeBrowser(s.browser); s = await openPage(url, w, h); since = 0;
      }
    }
    since++;
    if (!ff.stdin.write(buf)) await new Promise((r) => ff.stdin.once('drain', r));
  }
  ff.stdin.end(); await done;
  await closeBrowser(s.browser);
}

async function frames(cut, fmt) {
  const cta = opt('--cta', 'pre'), preview = flag('--preview'), nw = +opt('--workers', 6), only = opt('--only', '');
  const C = CUTS[cut], total = Math.round(C.dur * FPS), endF = Math.round(C.shots[C.shots.length - 1].t0 * FPS);
  const step = preview ? 3 : 1;
  const dir = segDir(cut, fmt, preview); fs.mkdirSync(dir, { recursive: true });
  // segments: the body in fixed 150-frame chunks (5 s; a multiple of the preview step), then the end card in its
  // own chunks. Workers pull chunks from the queue; a finished chunk leaves <file>.done, so a run can resume.
  const CH = 150, jobs = [];
  if (cta !== 'play' && only !== 'end') {
    for (let i = 0; i * CH < endF; i++) jobs.push({ f0: i * CH, f1: Math.min(endF, (i + 1) * CH), file: path.join(dir, `seg_${String(i).padStart(2, '0')}.mp4`) });
  }
  for (let i = 0; endF + i * CH < total; i++) jobs.push({ f0: endF + i * CH, f1: Math.min(total, endF + (i + 1) * CH), file: path.join(dir, `end_${cta}_${i}.mp4`) });
  const todo = jobs.filter((j) => !(fs.existsSync(j.file + '.done') && fs.existsSync(j.file)));
  const t0 = Date.now(); let next = 0;
  const run = async () => { while (next < todo.length) { const j = todo[next++]; await worker(cut, fmt, cta, preview, j.f0, j.f1, j.file); fs.writeFileSync(j.file + '.done', ''); console.log(`  ${path.relative(ROOT, j.file)} frames ${j.f0}-${j.f1 - 1}`); } };  await Promise.all(Array.from({ length: Math.min(nw, todo.length) }, run));
  console.log(`frames ${cut}s ${fmt} ${cta}${preview ? ' preview' : ''}: ${((Date.now() - t0) / 1000).toFixed(0)} s`);
}

function mux(cut, fmt) {
  const cta = opt('--cta', 'pre'), preview = flag('--preview');
  const dir = segDir(cut, fmt, preview);
  const mp4 = fs.readdirSync(dir).filter((f) => f.endsWith('.mp4'));
  const segs = mp4.filter((f) => f.startsWith('seg_')).sort().concat(mp4.filter((f) => f.startsWith(`end_${cta}_`)).sort());
  const list = path.join(dir, `list_${cta}.txt`);
  fs.writeFileSync(list, segs.map((f) => `file '${path.join(dir, f).replace(/\\/g, '/')}'`).join('\n'));
  const wav = path.join(OUT, 'audio', `trailer_${cut}s_master.wav`);
  const name = nameOf(cut, fmt, cta, preview);
  const out = path.join(preview ? WORK : OUT, name + '.mp4');
  const vert = fmt === '9x16';
  const v = preview ? ['-c:v', 'libx264', '-preset', 'fast', '-crf', '23', '-pix_fmt', 'yuv420p']
    : ['-c:v', 'libx264', '-preset', 'slow', '-profile:v', 'high', '-level:v', vert ? '4.2' : '4.1', '-crf', '15', '-maxrate', '24M', '-bufsize', '48M',
      '-pix_fmt', 'yuv420p', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', '-x264-params', 'keyint=30:min-keyint=1'];
  execFileSync(FFMPEG, ['-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', list, '-i', wav,
    '-map', '0:v', '-map', '1:a', ...v, '-vf', 'format=yuv420p', '-r', String(preview ? FPS / 3 : FPS),
    '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-ac', '2', '-shortest', '-movflags', '+faststart', out], { stdio: 'inherit' });
  console.log('wrote', path.relative(ROOT, out));
}

(async () => {
  const [cmd, cut, fmt] = args;
  fs.mkdirSync(WORK, { recursive: true });
  if (cmd === 'cues') {
    for (const k of Object.keys(CUTS)) {
      const C = CUTS[k];
      const j = { cut: +k, dur: C.dur, fps: FPS, score: C.score, shots: C.shots.map((s) => ({ id: s.id, t0: s.t0, t1: s.t1 })),
        cues: C.cues.map(([t, id, db, pan, o]) => Object.assign({ t, id, db, pan }, o || {})) };
      fs.writeFileSync(path.join(WORK, `cues_${k}.json`), JSON.stringify(j, null, 1));
      console.log('wrote', path.relative(ROOT, path.join(WORK, `cues_${k}.json`)), j.cues.length, 'cues');
    }
  } else if (cmd === 'frames') await frames(cut, fmt);
  else if (cmd === 'mux') mux(cut, fmt);
  else console.log('usage: node tools/trailer/video.js cues | frames <30|15> <16x9|9x16> [--cta play] [--preview] | mux <30|15> <16x9|9x16> [--cta play] [--preview]');
})().catch((e) => { console.error(e); process.exit(1); });
