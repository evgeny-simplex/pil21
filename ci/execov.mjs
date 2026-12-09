import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { readForms, toText } from './lisp.mjs';

const [COV, LL, SRC, ...TREES] = process.argv.slice(2);
const isList = (x) => x && (x.t === 'list' || (x.t === 'atom' && x.v === 'NIL'));
const order = ['main.l', 'gc.l', 'big.l', 'sym.l', 'io.l', 'db.l', 'apply.l', 'flow.l', 'subr.l'];

const defs = new Map();
for (const f of fs.readdirSync(SRC).filter((f) => f.endsWith('.l') && !['ext.l', 'ht.l'].includes(f))) {
  for (const x of readForms(fs.readFileSync(path.join(SRC, f), 'utf8'))) {
    if (x.t !== 'list' || !x.items[0] || x.items[0].t !== 'atom' || x.items[0].v !== 'de') continue;
    let it = x.items.slice(1);
    if (it[0] && it[0].t === 'atom' && it[0].v === 'T') continue;
    if (it.length >= 2 && !isList(it[1])) it = it.slice(1);
    if (isList(it[1]) && it.length > 2 && !defs.has(toText(it[0]))) defs.set(toText(it[0]), `${f}:${x.l}`);
  }
}

const syms = new Map();
for (const l of execFileSync('nm', ['--defined-only', path.join(COV, 'sc')], { encoding: 'utf8', maxBuffer: 1 << 28 }).split('\n')) {
  const x = l.match(/^([0-9a-f]+) [tTwW] (\S+)$/);
  if (x && !syms.has(BigInt('0x' + x[1]))) syms.set(BigInt('0x' + x[1]), x[2]);
}

const skipped = new Set();
{
  let name = null, first = false;
  for (const l of fs.readFileSync(LL, 'utf8').split('\n')) {
    let x;
    if ((x = l.match(/^define [^@]*@("?)([^"(]+)\1\(/))) { name = x[2]; first = true; }
    else if (name && first && /^  (br|switch|ret|unreachable|indirectbr|resume)\b/.test(l)) {
      if (/^  unreachable\b/.test(l)) skipped.add(name);
      first = false;
    } else if (l === '}') name = null;
  }
}

function measure(t) {
  const entries = new Map();
  let name = null;
  for (const l of fs.readFileSync(path.join(COV, t + '.txt'), 'utf8').split('\n')) {
    let x;
    if ((x = l.match(/^  (\S.*):$/))) name = x[1].replace(/^.*;/, '');
    else if (name && (x = l.match(/^    Block counts: \[(.*)\]/))) entries.set(name, (entries.get(name) || 0) + Number(x[1].split(',')[0]));
  }
  const dir = path.join(COV, 'dumps', t);
  let table = null;
  const files = fs.readdirSync(dir).map((f) => path.join(dir, f));
  for (const f of files) {
    const rows = fs.readFileSync(f, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' '));
    if (!table) table = rows.map(([pc, fl]) => ({ pc: BigInt('0x' + pc), entry: (Number(fl) & 1) === 1, hit: false }));
    if (rows.length !== table.length) throw new Error(`${f}: ${rows.length} blocks, expected ${table.length}`);
    rows.forEach(([, , h], k) => { if (h === '1') table[k].hit = true; });
  }
  const blocks = new Map();
  let cur = null;
  for (const b of table) {
    if (b.entry) { cur = []; blocks.set(syms.get(b.pc), cur); }
    cur.push(b.hit);
  }
  const rows = new Map();
  for (const f of new Set([...entries.keys(), ...blocks.keys()])) {
    const bl = blocks.get(f) || [(entries.get(f) || 0) > 0];
    const entered = (entries.get(f) || 0) > 0;
    rows.set(f, { f, at: defs.get(f) || '(no de form)', blocks: bl.length, hit: bl.filter(Boolean).length, entered, disagree: blocks.has(f) && bl[0] !== entered, uninstr: !blocks.has(f) && !skipped.has(f) });
  }
  return { rows, dumps: files.length };
}

const res = TREES.map((t) => ({ t, ...measure(t) }));
const file = (r) => r.at.split(':')[0];
const files = [...new Set([...res[0].rows.values()].map(file))].sort((a, b) => (order.indexOf(a) + 1 || 99) - (order.indexOf(b) + 1 || 99));
console.log(`functions entered and blocks executed by ./pil lib/test.l, per source file: ${TREES.join(' / ')}`);
for (const f of [...files, '(all)']) {
  const parts = res.map(({ rows }) => {
    const rs = [...rows.values()].filter((r) => f === '(all)' || file(r) === f);
    return { n: rs.length, e: rs.filter((r) => r.entered).length, b: rs.reduce((s, r) => s + r.blocks, 0), h: rs.reduce((s, r) => s + r.hit, 0) };
  });
  console.log(`  ${f.padEnd(14)} functions ${parts[0].n}: ${parts.map((p) => p.e).join(' / ')}   blocks ${parts[0].b}: ${parts.map((p) => p.h).join(' / ')}`);
}
for (const { t, dumps, rows } of res) {
  const odd = [...rows.values()].filter((r) => r.disagree || r.uninstr);
  console.log(`${t}: ${dumps} dumps; SanitizerCoverage and PGO ${odd.length ? 'differ: ' + odd.map((r) => r.f).join(' ') : 'agree on every function'}`);
}
if (res.length > 1) {
  const [a, b] = [res[0].rows, res[res.length - 1].rows];
  const now = [...b.values()].filter((r) => r.entered && !(a.get(r.f) || {}).entered);
  const lost = [...a.values()].filter((r) => r.entered && !(b.get(r.f) || {}).entered);
  const never = [...b.values()].filter((r) => !r.entered);
  console.log(`entered now, not before (${now.length}): ${now.map((r) => `${r.f} ${r.at}`).join(', ')}`);
  console.log(`entered before, not now (${lost.length}): ${lost.map((r) => r.f).join(' ') || 'none'}`);
  console.log(`never entered (${never.length}): ${never.map((r) => `${r.f} ${r.at}`).join(', ')}`);
}
fs.writeFileSync(path.join(COV, 'execov.json'), JSON.stringify(res.map(({ t, rows }) => ({ t, rows: [...rows.values()] }))) + '\n');
