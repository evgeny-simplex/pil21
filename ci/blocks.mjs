import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

const [FNS, OUT, ...SPECS] = process.argv.slice(2);
const core = new Set(fs.readFileSync(FNS, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' ')[0]));
const list = (s) => s.split(',').filter(Boolean);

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

function entries(files) {
  const m = new Map();
  for (const file of files.filter((f) => fs.existsSync(f))) {
    let name = null;
    for (const l of fs.readFileSync(file, 'utf8').split('\n')) {
      let x;
      if ((x = l.match(/^  (\S.*):$/))) name = x[1].replace(/^.*;/, '');
      else if (name && (x = l.match(/^    Block counts: \[(.*)\]/))) m.set(name, (m.get(name) || 0) + Number(x[1].split(',')[0]));
    }
  }
  return m;
}

function flags(dirs) {
  let table = null;
  const files = dirs.flatMap((d) => (fs.existsSync(d) ? fs.readdirSync(d).map((f) => path.join(d, f)) : []));
  for (const f of files) {
    const rows = fs.readFileSync(f, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' '));
    if (!table) table = rows.map(([pc, fl]) => ({ pc: BigInt('0x' + pc), entry: (Number(fl) & 1) === 1, hit: false }));
    if (rows.length !== table.length) throw new Error(`${f}: ${rows.length} blocks, expected ${table.length}`);
    rows.forEach(([, , h], k) => {
      if (h === '1') table[k].hit = true;
    });
  }
  return { table, files: files.length };
}

function functions(table, syms) {
  const m = new Map();
  let cur = null;
  for (const b of table) {
    if (b.entry) {
      const name = syms.get(b.pc);
      if (!name) throw new Error(`no symbol at ${b.pc.toString(16)}`);
      cur = { name, blocks: [] };
      m.set(name, cur);
    }
    if (!cur) throw new Error('a block precedes the first function entry');
    cur.blocks.push(b.hit);
  }
  return m;
}

const report = [];
let bad = 0;
for (let k = 0; k < SPECS.length; k += 7) {
  const [label, bin, ll, existing, proposed, exShows, prShows] = SPECS.slice(k, k + 7);
  const syms = symbols(bin), skipped = unreachableEntry(ll);
  const ex = flags(list(existing)), all = flags([...list(existing), ...list(proposed)]);
  if (!ex.table || !all.table) throw new Error(`${label}: no coverage data`);
  const fe = functions(ex.table, syms), fa = functions(all.table, syms);
  const pe = entries(list(exShows)), pa = entries([...list(exShows), ...list(prShows)]);
  const defined = new Set([...pa.keys()]);
  const rows = [], absent = [], bySkip = [];
  for (const f of [...core].sort()) {
    if (fa.has(f)) {
      const b = fa.get(f).blocks, e = fe.get(f).blocks;
      rows.push({ f, from: 'sancov', blocks: b.length, existing: e.filter(Boolean).length, all: b.filter(Boolean).length });
    } else if (skipped.has(f) && defined.has(f)) {
      bySkip.push(f);
      rows.push({ f, from: 'pgo', blocks: 1, existing: (pe.get(f) || 0) > 0 ? 1 : 0, all: (pa.get(f) || 0) > 0 ? 1 : 0 });
    } else if (defined.has(f)) {
      absent.push(f);
      bad++;
    }
  }
  const disagree = rows.filter((r) => r.from === 'sancov').flatMap((r) => [['existing', pe], ['all', pa]].filter(([key, p]) => (r[key] > 0) !== ((p.get(r.f) || 0) > 0)).map(([key, p]) => `${r.f}:${key}:sancov=${r[key]},pgo=${p.get(r.f) || 0}`));
  bad += disagree.length;
  const sum = (key) => rows.reduce((s, r) => s + r[key], 0);
  const r = {
    label,
    dumps: { existing: ex.files, all: all.files },
    functions: rows.length,
    notInBinary: [...core].filter((f) => !defined.has(f) && !fa.has(f)).sort(),
    fromPgo: bySkip,
    absent,
    disagree,
    entered: { existing: rows.filter((r) => r.existing > 0).length, all: rows.filter((r) => r.all > 0).length },
    full: { existing: rows.filter((r) => r.existing === r.blocks).length, all: rows.filter((r) => r.all === r.blocks).length },
    blocks: { total: sum('blocks'), existing: sum('existing'), all: sum('all') },
    rows,
  };
  report.push(r);
  console.log(`${label}: ${r.functions} core functions${r.notInBinary.length ? `, not in this binary: ${r.notInBinary.join(' ')}` : ''}`);
  console.log(`  single block ending in a call that does not return, entry from the PGO counter: ${bySkip.length}`);
  console.log(`  entered: existing tests ${r.entered.existing}, with proposed ${r.entered.all}`);
  console.log(`  every block executed: existing tests ${r.full.existing}, with proposed ${r.full.all}`);
  console.log(`  blocks: ${r.blocks.total}, executed by existing tests ${r.blocks.existing}, with proposed ${r.blocks.all}`);
  console.log(`  entered by SanitizerCoverage and by the PGO entry counter: ${disagree.length ? 'differ: ' + disagree.join(' ') : 'the same'}`);
  if (absent.length) console.log(`  in the binary, not instrumented: ${absent.join(' ')}`);
  console.log(`  dumps: ${r.dumps.existing} existing, ${r.dumps.all} in all`);
}
fs.writeFileSync(OUT, JSON.stringify(report) + '\n');
process.exit(bad ? 1 : 0);
