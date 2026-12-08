import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { readForms, toText } from './lisp.mjs';

const [FNS, OUT, BASE, FIRST, DIR] = process.argv.slice(2);
const binaries = [
  { name: 'pil21 executable', product: 'pil21', existing: ['suite'], proposed: ['proposed'] },
  { name: 'pil21 shared library', product: 'pil21', existing: ['so'], proposed: ['reflect-so', 'libtests-so'] },
  { name: 'picolisp-lib shared library', product: 'picolisp-lib', existing: ['lib', 'demos-lib'], proposed: ['reflect-lib', 'libtests-lib'] },
];

function parse(group) {
  const file = path.join(DIR, group + '.txt');
  const m = new Map();
  if (!fs.existsSync(file)) return m;
  const text = fs.readFileSync(file, 'utf8');
  if (!/entry_first = 1/.test(text)) throw new Error(`${file}: the first counter is not the entry count`);
  let name = null;
  for (const l of text.split('\n')) {
    let x;
    if ((x = l.match(/^  (\S.*):$/))) name = x[1].replace(/^.*;/, '');
    else if (name && (x = l.match(/^    Block counts: \[(.*)\]/))) m.set(name, (m.get(name) || 0) + Number(x[1].split(',')[0]));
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

const profiles = new Map();
for (const b of binaries) for (const g of [...b.existing, ...b.proposed]) profiles.set(g, parse(g));
const pil = defs(BASE, 'src'), min = defs(FIRST, 'minlib/src');
const fns = fs.readFileSync(FNS, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' '));
const entered = (f, groups) => groups.some((g) => (profiles.get(g).get(f) || 0) > 0);
const inBinary = (f, b) => [...b.existing, ...b.proposed].some((g) => profiles.get(g).has(f));
const rows = fns.map(([f, at]) => ({
  f, at, pil21: pil.get(f) || null, minlib: min.get(f) || null,
  binaries: Object.fromEntries(binaries.map((b) => [b.name, inBinary(f, b) ? { existing: entered(f, b.existing), all: entered(f, [...b.existing, ...b.proposed]) } : null])),
}));
const count = (pred) => rows.filter(pred).length;
const units = [
  ...binaries.map((b) => ({ name: b.name, bs: [b] })),
  ...['pil21', 'picolisp-lib'].map((p) => ({ name: `${p} (its binaries together)`, bs: binaries.filter((b) => b.product === p) })),
  { name: 'both products together', bs: binaries },
];
console.log(`core functions: ${fns.length}`);
console.log('functions entered: in the binary, by the existing tests, with the proposed tests');
for (const u of units) {
  const has = (r) => u.bs.some((b) => r.binaries[b.name]);
  const ex = (r) => u.bs.some((b) => r.binaries[b.name] && r.binaries[b.name].existing);
  const all = (r) => u.bs.some((b) => r.binaries[b.name] && r.binaries[b.name].all);
  console.log(`  ${u.name}: ${count(has)} ${count(ex)} ${count(all)}`);
  u.never = rows.filter((r) => has(r) && !all(r)).map((r) => r.f);
}
for (const u of units.slice(3, 5)) console.log(`never entered in ${u.name}, with the proposed tests: ${u.never.map((f) => `${f} (${(rows.find((r) => r.f === f).pil21) || 'new'})`).join(' ') || 'none'}`);
const any = (r, key) => Object.values(r.binaries).some((v) => v && v[key]);
const files = new Map();
for (const r of rows) {
  const f = r.pil21 ? r.pil21.split(':')[0] : 'not in pil21 at the base';
  const s = files.get(f) || { all: 0, before: 0, after: 0 };
  s.all++;
  if (any(r, 'existing')) s.before++;
  if (any(r, 'all')) s.after++;
  files.set(f, s);
}
console.log('pil21 source at the base: core functions, entered in any binary by the existing tests, with the proposed tests');
for (const [f, s] of [...files].sort((a, b) => b[1].all - a[1].all)) console.log(`  ${f}: ${s.all} ${s.before} ${s.after}`);
fs.writeFileSync(OUT, JSON.stringify(rows) + '\n');
