import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

const [FNS, OUT, ...SPECS] = process.argv.slice(2);
const core = new Set(fs.readFileSync(FNS, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' ')[0]));

function symbols(bin) {
  const m = new Map();
  for (const l of execFileSync('nm', ['--defined-only', bin], { encoding: 'utf8', maxBuffer: 1 << 28 }).split('\n')) {
    const x = l.match(/^([0-9a-f]+) [tTwW] (\S+)$/);
    if (x && !m.has(BigInt('0x' + x[1]))) m.set(BigInt('0x' + x[1]), x[2]);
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
for (let k = 0; k < SPECS.length; k += 4) {
  const [label, bin, existing, proposed] = SPECS.slice(k, k + 4);
  const syms = symbols(bin);
  const ex = flags(existing.split(',')), all = flags([...existing.split(','), ...proposed.split(',')]);
  if (!ex.table || !all.table) throw new Error(`${label}: no coverage data`);
  const fe = functions(ex.table, syms), fa = functions(all.table, syms);
  const names = [...fa.keys()].filter((n) => core.has(n)).sort();
  const row = (n) => ({ f: n, blocks: fa.get(n).blocks.length, existing: fe.get(n).blocks.filter(Boolean).length, all: fa.get(n).blocks.filter(Boolean).length });
  const rows = names.map(row);
  const sum = (key) => rows.reduce((s, r) => s + r[key], 0);
  const r = {
    label,
    dumps: { existing: ex.files, all: all.files },
    functions: rows.length,
    missing: [...core].filter((n) => !fa.has(n)).sort(),
    entered: { existing: rows.filter((r) => fe.get(r.f).blocks[0]).length, all: rows.filter((r) => fa.get(r.f).blocks[0]).length },
    full: { existing: rows.filter((r) => r.existing === r.blocks).length, all: rows.filter((r) => r.all === r.blocks).length },
    blocks: { total: sum('blocks'), existing: sum('existing'), all: sum('all') },
    rows,
  };
  report.push(r);
  console.log(`${label}: ${r.functions} core functions, ${r.missing.length} absent${r.missing.length ? ' (' + r.missing.join(' ') + ')' : ''}`);
  console.log(`  entered: existing tests ${r.entered.existing}, with proposed ${r.entered.all}`);
  console.log(`  every block executed: existing tests ${r.full.existing}, with proposed ${r.full.all}`);
  console.log(`  blocks: ${r.blocks.total}, executed by existing tests ${r.blocks.existing}, with proposed ${r.blocks.all}`);
  console.log(`  dumps: ${r.dumps.existing} existing, ${r.dumps.all} in all`);
}
fs.writeFileSync(OUT, JSON.stringify(report) + '\n');
