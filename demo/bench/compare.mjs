// node bench/compare.mjs base other [...]: medians side by side.
import { readFile } from 'node:fs/promises';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
const here = dirname(fileURLToPath(import.meta.url));
const runs = await Promise.all(
  process.argv.slice(2).map(async (l) => JSON.parse(await readFile(join(here, 'results', `${l}.json`), 'utf8'))),
);
const [base] = runs;
const rows = {};
for (const k of Object.keys(base.summary)) {
  rows[k] = {};
  for (const r of runs) {
    const m = r.summary[k]?.median;
    const d =
      r === base || m === undefined
        ? ''
        : ` (${m - base.summary[k].median >= 0 ? '+' : ''}${(((m - base.summary[k].median) / base.summary[k].median) * 100).toFixed(0)}%)`;
    rows[k][r.label] = `${m}${d}`;
  }
}
rows['bundle gzip KB'] = Object.fromEntries(runs.map((r) => [r.label, r.bundle.gzipKB]));
console.table(rows);
