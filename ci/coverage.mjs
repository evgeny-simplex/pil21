import fs from 'node:fs';
import { execFileSync } from 'node:child_process';
import { readForms, toText } from './lisp.mjs';

const [FNS, OUT, BASE, FIRST, ...SHOWS] = process.argv.slice(2);
const groups = ['pil21 suite', 'pil21 shared library: sotest, calls', 'picolisp-lib: sotest, calls', 'test/src/core.l', 'reflect, pil21 shared library', 'reflect, picolisp-lib'];

function parse(file) {
  const m = new Map();
  if (!fs.existsSync(file)) return m;
  const text = fs.readFileSync(file, 'utf8');
  if (!/entry_first = 1/.test(text)) throw new Error(`${file}: the first counter is not the entry count`);
  let name = null;
  for (const l of text.split('\n')) {
    let x;
    if ((x = l.match(/^  (\S.*):$/))) name = x[1].replace(/^.*;/, '');
    else if (name && (x = l.match(/^    Block counts: \[(.*)\]/))) {
      const c = x[1].split(',').map(Number);
      m.set(name, (m.get(name) || 0) + c[0]);
    }
  }
  return m;
}

const git = (...a) => execFileSync('git', a, { encoding: 'utf8', maxBuffer: 1 << 28 });
const isList = (x) => x && (x.t === 'list' || (x.t === 'atom' && x.v === 'NIL'));
function defs(sha, dir) {
  const m = new Map();
  for (const f of git('ls-tree', '--name-only', sha, dir + '/').split('\n').filter((f) => f.endsWith('.l'))) {
    for (const x of readForms(git('show', `${sha}:${f}`))) {
      if (x.t !== 'list' || !x.items[0] || x.items[0].v !== 'de') continue;
      let it = x.items.slice(1);
      if (it[0] && it[0].t === 'atom' && it[0].v === 'T') continue;
      if (it.length >= 2 && !isList(it[1])) it = it.slice(1);
      if (isList(it[1]) && it.length > 2 && !m.has(toText(it[0]))) m.set(toText(it[0]), `${f}:${x.l}`);
    }
  }
  return m;
}

const runs = SHOWS.map(parse);
const pil = defs(BASE, 'src'), min = defs(FIRST, 'minlib/src');
const fns = fs.readFileSync(FNS, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' '));
const rows = fns.map(([f, at]) => ({ f, at, pil21: pil.get(f) || null, minlib: min.get(f) || null, counts: runs.map((r) => (r.has(f) ? r.get(f) : null)) }));
const executed = (r, ks) => ks.some((k) => r.counts[k] > 0);
const before = [0, 1, 2], after = [0, 1, 2, 3, 4, 5];
console.log(`core functions: ${fns.length}`);
groups.forEach((g, k) => console.log(`executed by ${g}: ${rows.filter((r) => r.counts[k] > 0).length}`));
console.log(`executed by the existing tests: ${rows.filter((r) => executed(r, before)).length}`);
console.log(`executed with the proposed tests: ${rows.filter((r) => executed(r, after)).length}`);
console.log(`not in any profile: ${rows.filter((r) => r.counts.every((c) => c === null)).map((r) => r.f).join(' ') || 'none'}`);
console.log(`never executed by the existing tests: ${rows.filter((r) => !executed(r, before)).map((r) => `${r.f} (${r.pil21 || 'new'})`).join(' ')}`);
console.log(`never executed with the proposed tests: ${rows.filter((r) => !executed(r, after)).map((r) => `${r.f} (${r.pil21 || 'new'})`).join(' ')}`);
const files = new Map();
for (const r of rows) {
  const f = r.pil21 ? r.pil21.split(':')[0] : 'not in pil21 at the base';
  const s = files.get(f) || { all: 0, before: 0, after: 0 };
  s.all++;
  if (executed(r, before)) s.before++;
  if (executed(r, after)) s.after++;
  files.set(f, s);
}
console.log('pil21 source at the base: core functions, executed by the existing tests, with the proposed tests');
for (const [f, s] of [...files].sort((a, b) => b[1].all - a[1].all)) console.log(`  ${f}: ${s.all} ${s.before} ${s.after}`);
fs.writeFileSync(OUT, JSON.stringify(rows) + '\n');
