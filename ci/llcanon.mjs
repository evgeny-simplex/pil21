import fs from 'node:fs';

const [A, B] = process.argv.slice(2);

function entities(file) {
  const text = fs.readFileSync(file, 'utf8');
  const strings = new Map();
  for (const m of text.matchAll(/^(@\$\d+) = private constant (.*)$/gm)) strings.set(m[1], m[2]);
  const names = new Map([...new Set(strings.values())].sort().map((c, k) => [c, '@$s' + k]));
  const renamed = text.replace(/@\$\d+\b/g, (s) => (strings.has(s) ? names.get(strings.get(s)) : s));
  const lines = renamed.split('\n');
  const out = [];
  for (let k = 0; k < lines.length; k++) {
    const l = lines[k];
    if (l.trim() === '') continue;
    let end = k;
    if (l.startsWith('define ')) while (end < lines.length - 1 && lines[end] !== '}') end++;
    else if (/^@\S+ = .*\[$/.test(l)) while (end < lines.length - 1 && !lines[end].startsWith(']') && !(end > k && lines[end].trimEnd().endsWith(']'))) end++;
    out.push(lines.slice(k, end + 1).join('\n'));
    k = end;
  }
  return { out, strings: strings.size, names };
}

const a = entities(A), b = entities(B);
const count = (list) => list.reduce((m, e) => m.set(e, (m.get(e) || 0) + 1), new Map());
const ca = count(a.out), cb = count(b.out);
const onlyFull = (x, y) => [...x].filter(([e, n]) => (y.get(e) || 0) < n).map(([e]) => e);
const fullA = onlyFull(ca, cb), fullB = onlyFull(cb, ca);
const onlyA = fullA.map((e) => e.split('\n')[0].slice(0, 100)), onlyB = fullB.map((e) => e.split('\n')[0].slice(0, 100));
for (const e of fullA) {
  const f = fullB.find((g) => g.split('\n')[0] === e.split('\n')[0]);
  if (!f) continue;
  const la = e.split('\n'), lb = f.split('\n');
  for (let k = 0, shown = 0; k < Math.max(la.length, lb.length) && shown < 8; k++) {
    if (la[k] !== lb[k]) { console.log(`  ${k}< ${(la[k] || '').slice(0, 160)}\n  ${k}> ${(lb[k] || '').slice(0, 160)}`); shown++; }
  }
}
const sameOrder = a.out.join('\n') === b.out.join('\n');
console.log(`${A}: ${a.out.length} entities, ${a.strings} strings; ${B}: ${b.out.length} entities, ${b.strings} strings`);
console.log(onlyA.length || onlyB.length
  ? `differ: ${onlyA.length} only in the first, ${onlyB.length} only in the second`
  : `same entities, each byte-identical after naming string constants by content; ${sameOrder ? 'same order' : 'different order'}`);
for (const e of onlyA.slice(0, 20)) console.log('  < ' + e);
for (const e of onlyB.slice(0, 20)) console.log('  > ' + e);
process.exit(onlyA.length || onlyB.length ? 1 : 0);
