// Navigation benchmark for the demo app. Builds nothing: serves ../dist (run `pnpm build` first).
// Usage: node bench/run.mjs [label] [--runs=N] [--cpu=4] [--animated]
// Writes bench/results/<label>.json and prints medians.
import { chromium } from '@playwright/test';
import { createServer } from 'node:http';
import { readFile, mkdir, writeFile, readdir, stat } from 'node:fs/promises';
import { gzipSync } from 'node:zlib';
import { join, extname, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const dist = process.argv.find((a) => a.startsWith('--dist='))?.slice(7) ?? join(here, '..', 'dist');
const args = process.argv.slice(2);
const label = args.find((a) => !a.startsWith('--')) ?? 'run';
const opt = (name, d) => Number(args.find((a) => a.startsWith(`--${name}=`))?.split('=')[1] ?? d);
const RUNS = opt('runs', 30);
const CPU = opt('cpu', 4);
const animated = args.includes('--animated');

const types = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.svg': 'image/svg+xml',
  '.json': 'application/json',
};
const server = createServer(async (req, res) => {
  const path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  const file = join(dist, path.endsWith('/') ? path + 'index.html' : path);
  try {
    const body = await readFile(file);
    res.writeHead(200, { 'content-type': types[extname(file)] ?? 'application/octet-stream' });
    res.end(body);
  } catch {
    res.writeHead(404).end();
  }
});
await new Promise((r) => server.listen(0, r));
const base = `http://localhost:${server.address().port}/`;
const query = `?ionic:mode=ios${animated ? '' : '&ionic:animated=false'}`;

const browser = await chromium.launch();
const context = await browser.newContext({ viewport: { width: 390, height: 844 } });
const page = await context.newPage();
const cdp = await context.newCDPSession(page);
await cdp.send('Emulation.setCPUThrottlingRate', { rate: CPU });
const errors = [];
page.on('pageerror', (e) => errors.push(e.message));

/**
 * Clicks `click` inside the page and resolves with the ms until `done()` holds on an animation frame, with no
 * Playwright round trip inside the measurement.
 */
async function timed(click, done) {
  return page.evaluate(
    ([click, done]) =>
      new Promise((resolve, reject) => {
        const isDone = new Function(`return (${done})()`);
        const el = document.querySelector(click);
        if (!el) return reject(new Error(`no ${click}`));
        const t0 = performance.now();
        el.click();
        const deadline = t0 + 10_000;
        const tick = () => {
          if (isDone()) return resolve(performance.now() - t0);
          if (performance.now() > deadline) return reject(new Error(`timeout waiting after ${click}`));
          requestAnimationFrame(tick);
        };
        requestAnimationFrame(tick);
      }),
    [click, done.toString()],
  );
}

// "Settled": the target page is in the DOM, visible to Ionic (no ion-page-invisible / ion-page-hidden), and no
// other page in its outlet is still visible.
const settled = (sel) => `() => {
  const p = [...document.querySelectorAll(${JSON.stringify(sel)})]
    .map((e) => e.closest('.ion-page'))
    .find((e) => e && !e.classList.contains('ion-page-hidden'));
  if (!p || p.classList.contains('ion-page-invisible')) return false;
  const outlet = p.parentElement;
  return [...outlet.children].filter((c) => c.classList.contains('ion-page') && !c.classList.contains('ion-page-hidden')).length === 1;
}`;
const gone = (sel) => `() => !document.querySelector(${JSON.stringify(sel)})`;

async function waitIdle() {
  await page.evaluate(() => new Promise((r) => requestAnimationFrame(() => setTimeout(r, 50))));
}

const results = { label, cpu: CPU, animated, runs: RUNS, scenarios: {} };
const add = (name, ms) => (results.scenarios[name] ??= []).push(ms);

// Boot: cold load of a deep link until its page settles.
for (let i = 0; i < Math.min(RUNS, 15); i++) {
  await page.goto('about:blank');
  const t0 = Date.now();
  await page.goto(`${base}${query}#/navigation/item/1`);
  await page.waitForFunction(new Function(`return (${settled('.nav-item[data-id="1"]')})()`), null, {
    polling: 'raf',
    timeout: 15_000,
  });
  add('boot-deep-link', Date.now() - t0);
}

await page.goto(`${base}${query}#/navigation`);
await page.waitForFunction(new Function(`return (${settled('#nav-push')})()`), null, { polling: 'raf' });
await waitIdle();

for (let i = 0; i < RUNS; i++) {
  add('push', await timed('#nav-push', settled('.nav-item[data-id="1"]')));
  await waitIdle();
  add('push-param', await timed('.nav-item[data-id="1"] .next', settled('.nav-item[data-id="2"]')));
  await waitIdle();
  add('back', await timed('.nav-item[data-id="2"] ion-back-button', gone('.nav-item[data-id="2"]')));
  await waitIdle();
  add('back-to-root', await timed('.nav-item[data-id="1"] ion-back-button', gone('.nav-item[data-id="1"]')));
  await waitIdle();
  add(
    'tab-switch',
    await timed('#tab-button-components', `() => location.hash === '#/components' && (${settled('[data-demo]')})()`),
  );
  await waitIdle();
  add(
    'tab-switch-back',
    await timed('#tab-button-navigation', `() => location.hash === '#/navigation' && (${settled('#nav-push')})()`),
  );
  await waitIdle();
}

await browser.close();
server.close();

// Static sizes.
async function files(dir) {
  const out = [];
  for (const name of await readdir(dir)) {
    const p = join(dir, name);
    if ((await stat(p)).isDirectory()) out.push(...(await files(p)));
    else out.push(p);
  }
  return out;
}
const js = (await files(dist)).filter((f) => f.endsWith('.js'));
let raw = 0,
  gz = 0;
for (const f of js) {
  const b = await readFile(f);
  raw += b.length;
  gz += gzipSync(b).length;
}
results.bundle = { jsFiles: js.length, rawKB: +(raw / 1024).toFixed(1), gzipKB: +(gz / 1024).toFixed(1) };
results.errors = errors;

const stats = (xs) => {
  const s = [...xs].sort((a, b) => a - b);
  const q = (p) => s[Math.min(s.length - 1, Math.floor(p * s.length))];
  return { median: +q(0.5).toFixed(1), p90: +q(0.9).toFixed(1), min: +s[0].toFixed(1), n: s.length };
};
results.summary = Object.fromEntries(Object.entries(results.scenarios).map(([k, v]) => [k, stats(v)]));
await mkdir(join(here, 'results'), { recursive: true });
await writeFile(join(here, 'results', `${label}.json`), JSON.stringify(results, null, 2));
console.log(label, `cpu x${CPU}`, animated ? 'animated' : 'no animation');
console.table(results.summary);
console.log('bundle', results.bundle, 'errors', errors.length);
