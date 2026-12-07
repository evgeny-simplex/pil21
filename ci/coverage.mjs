import fs from 'node:fs';

const [PARTITION, ...SHOWS] = process.argv.slice(2);
const partition = JSON.parse(fs.readFileSync(PARTITION, 'utf8'));
const groups = ['pil21 suite', 'pil21 shared library: sotest, calls', 'picolisp-lib: sotest, frame buffer'];

function parse(file) {
  const text = fs.readFileSync(file, 'utf8');
  if (!/entry_first = 1/.test(text)) throw new Error(`${file}: the first counter is not the entry count`);
  const m = new Map();
  let name = null;
  for (const l of text.split('\n')) {
    let x;
    if ((x = l.match(/^  (\S.*):$/))) name = x[1].replace(/^.*;/, '');
    else if (name && (x = l.match(/^    Block counts: \[(.*)\]/))) {
      const c = x[1].split(',').map(Number);
      m.set(name, { entry: c[0], counters: c.length, hit: c.filter((n) => n > 0).length });
    }
  }
  return m;
}
const runs = SHOWS.map(parse);
const coreFns = partition.coreKeys.filter((k) => k.startsWith('fn:')).map((k) => k.slice(3));
const rows = coreFns.map((f) => ({ f, counts: runs.map((r) => (r.has(f) ? r.get(f).entry : null)), blocks: runs.map((r) => r.get(f)) }));
const missing = rows.filter((r) => r.counts.every((c) => c === null));
const never = rows.filter((r) => r.counts.some((c) => c !== null) && r.counts.every((c) => !c));
console.log(`core functions: ${coreFns.length}`);
groups.forEach((g, k) => console.log(`executed by ${g}: ${rows.filter((r) => r.counts[k] > 0).length}`));
console.log(`executed by any: ${rows.filter((r) => r.counts.some((c) => c > 0)).length}`);
console.log(`never executed: ${never.length}`);
console.log(`not in any profile: ${missing.length}${missing.length ? ' (' + missing.map((r) => r.f).join(' ') + ')' : ''}`);
let counters = 0, hit = 0;
for (const r of rows) {
  const b = r.blocks.filter((x) => x && x.counters);
  if (!b.length) continue;
  counters += b[0].counters;
  hit += Math.max(...b.map((x) => x.hit));
}
console.log(`IR profile counters of core functions with a nonzero count in the run that reached most of them: ${hit} of ${counters}`);
console.log('never executed core functions:');
for (const r of never) console.log('  ' + r.f);
fs.writeFileSync('cov/coverage.json', JSON.stringify(rows.map((r) => ({ f: r.f, counts: r.counts })), null, 0));
