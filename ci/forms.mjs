import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { readForms } from './lisp.mjs';
import { splitCSource } from './csplit.mjs';

const [FROM, TO, MODE = 'report'] = process.argv.slice(2);
const git = (...a) => execFileSync('git', a, { encoding: 'utf8', maxBuffer: 1 << 28 });
const libDir = (sha) => ['picolisp-lib', 'minlib'].find((d) => git('ls-tree', '--name-only', sha, d).trim()) || null;

function units(sha) {
  const files = new Set(git('ls-tree', '-r', '--name-only', sha, '--', 'src', 'core', 'picolisp-lib/src', 'minlib/src').split('\n').filter(Boolean));
  const lisp = (dir) => [...files].filter((f) => path.dirname(f) === dir && f.endsWith('.l'));
  const some = (...l) => l.filter((f) => files.has(f));
  const lib = libDir(sha);
  const u = {
    'pil21 Lisp': [...lisp('src'), ...lisp('core')],
    'pil21 lib.c': some('src/lib.c', 'core/lib.c'),
    'pil21 lib.so.c': some('src/lib.so.c', 'core/lib.c'),
    'pil21 pico.h': some('src/pico.h', 'core/pico.h'),
  };
  if (lib) {
    u['picolisp-lib Lisp'] = [...lisp(lib + '/src'), ...lisp('core')];
    u['picolisp-lib lib.so.c'] = some(lib + '/src/lib.so.c', 'core/lib.c');
    u['picolisp-lib pico.h'] = some(lib + '/src/pico.h', 'core/pico.h');
  }
  return u;
}

const cache = new Map();
const text = (sha, f) => {
  const k = sha + ':' + f;
  if (!cache.has(k)) cache.set(k, git('show', k));
  return cache.get(k);
};
const items = (src, f) => (f.endsWith('.l')
  ? readForms(src).map((x) => src.slice(x.s, x.e))
  : splitCSource(src).items.filter((i) => i.kind !== 'comment').map((i) => i.text));
const lines = (src) => src.split('\n').filter((l) => l.trim() !== '');
const count = (list) => list.reduce((m, e) => m.set(e, (m.get(e) || 0) + 1), new Map());
const diff = (a, b) => {
  const ca = count(a), cb = count(b);
  let gone = 0, added = 0;
  for (const [e, n] of ca) gone += Math.max(0, n - (cb.get(e) || 0));
  for (const [e, n] of cb) added += Math.max(0, n - (ca.get(e) || 0));
  return { gone, added };
};

const a = units(FROM), b = units(TO);
let bad = 0;
const changed = git('diff', '--name-only', FROM, TO).split('\n').filter(Boolean);
const inUnits = new Set(Object.values(b).flat().concat(Object.values(a).flat()));
const outside = changed.filter((f) => !inUnits.has(f));
for (const name of new Set([...Object.keys(a), ...Object.keys(b)])) {
  const fa = a[name] || [], fb = b[name] || [];
  const all = (sha, fs, fn) => fs.flatMap((f) => fn(text(sha, f), f));
  const forms = diff(all(FROM, fa, items), all(TO, fb, items));
  const lns = diff(all(FROM, fa, lines), all(TO, fb, lines));
  const same = !forms.gone && !forms.added && !lns.gone && !lns.added;
  if (!same) bad++;
  console.log(`${same ? 'same' : 'DIFF'} ${name}: forms -${forms.gone} +${forms.added}, lines -${lns.gone} +${lns.added}`);
}
console.log(`files changed: ${changed.length}${outside.length ? `, outside these units: ${outside.join(' ')}` : ''}`);
if (MODE === 'equal') {
  if (bad || outside.length) {
    console.log('A move commit must keep every unit\'s top-level forms and non-blank lines and change no other file.');
    process.exit(1);
  }
  console.log('every top-level form and every non-blank line is kept, in each product');
}
