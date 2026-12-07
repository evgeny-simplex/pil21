import fs from 'node:fs';

const [FNS, OUT, ...SHOWS] = process.argv.slice(2);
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
const runs = SHOWS.map(parse);
const fns = fs.readFileSync(FNS, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' '));
const rows = fns.map(([f, at]) => ({ f, at, counts: runs.map((r) => (r.has(f) ? r.get(f) : null)) }));
const executed = (r, ks) => ks.some((k) => r.counts[k] > 0);
const before = [0, 1, 2], after = [0, 1, 2, 3, 4, 5];
console.log(`core functions: ${fns.length}`);
groups.forEach((g, k) => console.log(`executed by ${g}: ${rows.filter((r) => r.counts[k] > 0).length}`));
console.log(`executed by the existing tests: ${rows.filter((r) => executed(r, before)).length}`);
console.log(`executed with the proposed tests: ${rows.filter((r) => executed(r, after)).length}`);
console.log(`not in any profile: ${rows.filter((r) => r.counts.every((c) => c === null)).map((r) => r.f).join(' ') || 'none'}`);
console.log(`never executed by the existing tests: ${rows.filter((r) => !executed(r, before)).map((r) => `${r.f} (${r.at})`).join(' ')}`);
console.log(`never executed with the proposed tests: ${rows.filter((r) => !executed(r, after)).map((r) => `${r.f} (${r.at})`).join(' ')}`);
fs.writeFileSync(OUT, JSON.stringify(rows) + '\n');
