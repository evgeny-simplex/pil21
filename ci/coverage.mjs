import fs from 'node:fs';

const [PARTITION, ...SHOWS] = process.argv.slice(2);
const partition = JSON.parse(fs.readFileSync(PARTITION, 'utf8'));
const groups = ['pil21 suite', 'pil21 shared library: sotest, calls', 'picolisp-lib: sotest, frame buffer', 'proposed tests, test/src/core.l'];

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
const rows = coreFns.map((f) => ({ f, counts: runs.map((r) => (r.has(f) ? r.get(f).entry : null)) }));
const executed = (r, ks) => ks.some((k) => r.counts[k] > 0);
const before = [0, 1, 2], after = [0, 1, 2, 3];
console.log(`core functions: ${coreFns.length}`);
groups.forEach((g, k) => console.log(`executed by ${g}: ${rows.filter((r) => r.counts[k] > 0).length}`));
console.log(`executed by the existing tests: ${rows.filter((r) => executed(r, before)).length}`);
console.log(`executed with the proposed tests: ${rows.filter((r) => executed(r, after)).length}`);
console.log(`not in any profile: ${rows.filter((r) => r.counts.every((c) => c === null)).map((r) => r.f).join(' ') || 'none'}`);
console.log(`never executed by the existing tests: ${rows.filter((r) => !executed(r, before)).map((r) => r.f).join(' ')}`);
console.log(`never executed with the proposed tests: ${rows.filter((r) => !executed(r, after)).map((r) => r.f).join(' ')}`);
fs.writeFileSync('cov/coverage.json', JSON.stringify(rows, null, 0));
