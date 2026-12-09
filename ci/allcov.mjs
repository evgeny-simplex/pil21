import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { readForms, toText } from './lisp.mjs';

const [COV, X, LIB] = process.argv.slice(2);
const isList = (x) => x && (x.t === 'list' || (x.t === 'atom' && x.v === 'NIL'));
const order = ['main.l', 'gc.l', 'big.l', 'sym.l', 'io.l', 'db.l', 'apply.l', 'flow.l', 'subr.l', 'fb.l', 'glob.l', 'dec.l', 'lib/so.l', 'lib/files.l'];

function defs(dir, skip) {
  const m = new Map();
  const files = [...fs.readdirSync(dir).filter((f) => f.endsWith('.l')), ...fs.readdirSync(path.join(dir, 'lib')).filter((f) => f.endsWith('.l')).map((f) => 'lib/' + f)]
    .filter((f) => !skip.includes(f))
    .sort((a, b) => (order.indexOf(a) + 1 || 99) - (order.indexOf(b) + 1 || 99));
  for (const f of files) {
    const src = fs.readFileSync(path.join(dir, f), 'utf8');
    for (const x of readForms(src)) {
      if (x.t !== 'list' || !x.items[0] || x.items[0].t !== 'atom' || x.items[0].v !== 'de') continue;
      let it = x.items.slice(1);
      if (it[0] && it[0].t === 'atom' && it[0].v === 'T') continue;
      if (it.length >= 2 && !isList(it[1])) it = it.slice(1);
      if (isList(it[1]) && it.length > 2 && !m.has(toText(it[0]))) m.set(toText(it[0]), { file: f, line: x.l, text: src.slice(x.s, x.e) });
    }
  }
  return m;
}

function symbols(bin) {
  const m = new Map();
  for (const l of execFileSync('nm', ['--defined-only', bin], { encoding: 'utf8', maxBuffer: 1 << 28 }).split('\n')) {
    const x = l.match(/^([0-9a-f]+) [tTwW] (\S+)$/);
    if (x && !m.has(BigInt('0x' + x[1]))) m.set(BigInt('0x' + x[1]), x[2]);
  }
  return m;
}

function unreachableEntry(ll) {
  const s = new Set();
  let name = null, first = false;
  for (const l of fs.readFileSync(ll, 'utf8').split('\n')) {
    let x;
    if ((x = l.match(/^define [^@]*@("?)([^"(]+)\1\(/))) {
      name = x[2];
      first = true;
    } else if (name && first && /^  (br|switch|ret|unreachable|indirectbr|resume)\b/.test(l)) {
      if (/^  unreachable\b/.test(l)) s.add(name);
      first = false;
    } else if (l === '}') name = null;
  }
  return s;
}

function entries(group) {
  const m = new Map();
  const file = path.join(COV, group + '.txt');
  if (!fs.existsSync(file)) throw new Error(`${file}: missing`);
  let name = null;
  for (const l of fs.readFileSync(file, 'utf8').split('\n')) {
    let x;
    if ((x = l.match(/^  (\S.*):$/))) name = x[1].replace(/^.*;/, '');
    else if (name && (x = l.match(/^    Block counts: \[(.*)\]/))) m.set(name, (m.get(name) || 0) + Number(x[1].split(',')[0]));
  }
  return m;
}

function flags(group, syms) {
  const dir = path.join(COV, 'dumps', group);
  let table = null;
  const files = fs.existsSync(dir) ? fs.readdirSync(dir).map((f) => path.join(dir, f)) : [];
  for (const f of files) {
    const rows = fs.readFileSync(f, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' '));
    if (!table) table = rows.map(([pc, fl]) => ({ pc: BigInt('0x' + pc), entry: (Number(fl) & 1) === 1, hit: false }));
    if (rows.length !== table.length) throw new Error(`${f}: ${rows.length} blocks, expected ${table.length}`);
    rows.forEach(([, , h], k) => {
      if (h === '1') table[k].hit = true;
    });
  }
  if (!table) throw new Error(`${group}: no dumps`);
  fs.writeFileSync(path.join(COV, 'merged', group + '.txt'), table.map((b) => `${b.pc.toString(16)} ${b.entry ? 1 : 0} ${b.hit ? 1 : 0}`).join('\n') + '\n');
  const m = new Map();
  let cur = null;
  for (const b of table) {
    if (b.entry) {
      const name = syms.get(b.pc);
      if (!name) throw new Error(`no symbol at ${b.pc.toString(16)}`);
      cur = [];
      m.set(name, cur);
    }
    if (!cur) throw new Error('a block precedes the first function entry');
    cur.push(b.hit);
  }
  return { m, dumps: files.length };
}

const core = new Set(fs.readFileSync(path.join(COV, 'corefns.txt'), 'utf8').split('\n').filter(Boolean).map((l) => l.split(' ')[0]));
const pilDefs = defs(path.join(X, 'src'), ['ext.l', 'ht.l', 'lib/llvm.l', 'lib/ex.l']);
const libDefs = defs(path.join(X, LIB, 'src'), []);
const kind = (f, own, other) => (core.has(f) ? 'shared' : !own.has(f) ? 'other' : other.has(f) ? 'differing' : 'own');

const binaries = [
  { label: 'pil21 executable', bin: 'sc/picolisp', ll: 'src/base.ll', own: pilDefs, other: libDefs, groups: [['pil21', 'exe-pil21'], ['ours', 'exe-ours']] },
  { label: 'pil21 shared library', bin: 'sc/so/picolisp.so', ll: 'src/base.so.ll', own: pilDefs, other: libDefs, groups: [['pil21', 'so-pil21'], ['ours', 'so-ours']] },
  { label: 'Minlib 26.8.6 shared library', bin: 'sc/lib/picolisp.so', ll: `${LIB}/src/base.so.ll`, own: libDefs, other: pilDefs, groups: [['demos', 'lib-demos'], ['pil21', 'lib-pil21'], ['ours', 'lib-ours']] },
];

const report = [];
let bad = 0;
for (const b of binaries) {
  const syms = symbols(path.join(COV, b.bin)), skipped = unreachableEntry(path.join(X, b.ll));
  const sets = b.groups.map(([key, g]) => ({ key, sc: flags(g, syms), pgo: entries(g) }));
  const names = new Set([...sets[0].pgo.keys(), ...sets[0].sc.m.keys()]);
  const rows = [];
  for (const f of [...names].sort()) {
    const d = b.own.get(f);
    const row = { f, file: d ? d.file : '(no de form)', line: d ? d.line : 0, kind: kind(f, b.own, b.other), blocks: 0, entered: {}, hit: {} };
    const fromSc = sets[0].sc.m.has(f);
    if (!fromSc && !(skipped.has(f))) {
      row.uninstrumented = true;
      bad++;
    }
    row.blocks = fromSc ? sets[0].sc.m.get(f).length : 1;
    const union = new Array(row.blocks).fill(false);
    for (const s of sets) {
      const pe = (s.pgo.get(f) || 0) > 0;
      const bl = fromSc ? s.sc.m.get(f) : [pe];
      if (fromSc && bl[0] !== pe) {
        row.disagree = (row.disagree || []).concat(s.key);
        bad++;
      }
      row.entered[s.key] = pe;
      row.hit[s.key] = bl.filter(Boolean).length;
      bl.forEach((h, k) => {
        if (h) union[k] = true;
      });
    }
    row.entered.all = Object.values(row.entered).some(Boolean);
    row.hit.all = union.filter(Boolean).length;
    rows.push(row);
  }
  report.push({ label: b.label, dumps: Object.fromEntries(sets.map((s) => [s.key, s.sc.dumps])), rows });
  const keys = [...b.groups.map(([k]) => k), 'all'];
  console.log(`== ${b.label}: ${rows.length} generated functions, ${rows.reduce((s, r) => s + r.blocks, 0)} blocks; dumps ${sets.map((s) => `${s.key} ${s.sc.dumps}`).join(', ')}`);
  console.log(`   columns: functions, entered by ${keys.join(' / ')}; blocks, executed by ${keys.join(' / ')}`);
  const line = (name, rs) => console.log(`   ${name.padEnd(22)} ${String(rs.length).padStart(4)} ${keys.map((k) => String(rs.filter((r) => r.entered[k]).length).padStart(4)).join(' ')}   ${String(rs.reduce((s, r) => s + r.blocks, 0)).padStart(6)} ${keys.map((k) => String(rs.reduce((s, r) => s + r.hit[k], 0)).padStart(6)).join(' ')}`);
  const files = [...new Set(rows.map((r) => r.file))].sort((a, c) => (order.indexOf(a) + 1 || 99) - (order.indexOf(c) + 1 || 99));
  for (const file of files) line(file, rows.filter((r) => r.file === file));
  for (const k of ['shared', 'differing', 'own', 'other']) line(`(${k})`, rows.filter((r) => r.kind === k));
  line('(all)', rows);
  for (const k of ['differing', 'own']) {
    const never = rows.filter((r) => r.kind === k && !r.entered.all);
    console.log(`   ${k} functions never entered (${never.length}): ${never.map((r) => `${r.f} ${r.file}:${r.line}`).join(', ') || 'none'}`);
  }
  const never = rows.filter((r) => r.kind === 'shared' && !r.entered.all);
  console.log(`   shared functions never entered (${never.length}): ${never.map((r) => `${r.f} ${r.file}:${r.line}`).join(', ') || 'none'}`);
  const odd = rows.filter((r) => r.uninstrumented || r.disagree);
  if (odd.length) console.log(`   CHECK ${odd.map((r) => `${r.f}${r.uninstrumented ? ' not instrumented' : ''}${r.disagree ? ' sancov and pgo differ in ' + r.disagree.join(',') : ''}`).join('; ')}`);
}
fs.writeFileSync(path.join(COV, 'allcov.json'), JSON.stringify(report) + '\n');
process.exit(bad ? 1 : 0);
