// Copies the drafts for Ember (docs/rfcs) and the substates repro's README into site/upstream/, so the site shows
// them without keeping a second copy in git. Links between drafts become site links; links to the rest of the repo
// become GitHub links. Runs before `vitepress dev` and `vitepress build`.
import { mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, posix } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const out = join(root, 'site', 'upstream');
const repo = 'https://github.com/betocantu93/ionic-ember';

// Repo path -> site page. Anything else under the repo becomes a GitHub link.
const pages = new Map([['docs/rfcs/README.md', 'index']]);
for (const file of readdirSync(join(root, 'docs', 'rfcs'))) {
  if (/^\d\d-.*\.md$/.test(file)) pages.set(`docs/rfcs/${file}`, file.replace(/^\d\d-/, '').replace(/\.md$/, ''));
}
pages.set('repros/substates-strict-resolver/README.md', 'substates-repro');
pages.set('docs/rfcs/FILING.md', 'filing');
const pageOf = (path) => pages.get(path) ?? pages.get(posix.join(path, 'README.md'));

function rewrite(text, from) {
  const dir = posix.dirname(from);
  return text.replace(/\]\((?!https?:|#|mailto:)([^)\s]+)\)/g, (match, target) => {
    const [path, hash = ''] = target.split('#');
    const resolved = posix.normalize(posix.join(dir, path)).replace(/\/$/, '');
    const page = pageOf(resolved);
    const anchor = hash ? `#${hash}` : '';
    if (page) return `](./${page === 'index' ? '' : page}${anchor})`;
    const kind = /\.[a-z]+$/i.test(resolved) ? 'blob' : 'tree';
    return `](${repo}/${kind}/main/${resolved}${anchor})`;
  });
}

rmSync(out, { recursive: true, force: true });
mkdirSync(out, { recursive: true });
for (const [from, page] of pages) {
  const text = readFileSync(join(root, from), 'utf8');
  const source = `<!-- Generated from ${from} by site/scripts/upstream.mjs; edit that file. -->\n\n`;
  writeFileSync(join(out, `${page}.md`), source + rewrite(text, from));
}
console.log(`upstream: ${pages.size} pages in site/upstream/`);
