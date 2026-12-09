import fs from 'node:fs';
import { createHash } from 'node:crypto';

const [A, B] = process.argv.slice(2);

function entities(file) {
  const text = fs.readFileSync(file, 'utf8');
  const strings = new Map();
  for (const m of text.matchAll(/^(@\$\d+) = private constant (.*)$/gm)) strings.set(m[1], m[2]);
  const name = (c) => '@$s' + createHash('sha256').update(c).digest('hex').slice(0, 12);
  const renamed = text.replace(/@\$\d+\b/g, (s) => (strings.has(s) ? name(strings.get(s)) : s));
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
  return { out, strings: strings.size };
}

const key = (e) => {
  const l = e.split('\n')[0];
  const f = l.match(/^(define|declare) .*?(@[^\s(]+)\(/);
  const g = l.match(/^(@[^\s=]+) = /);
  return f ? `${f[1]} ${f[2]}` : g ? `global ${g[1]}` : l.slice(0, 100);
};
const a = entities(A), b = entities(B);
const count = (list) => list.reduce((m, e) => m.set(e, (m.get(e) || 0) + 1), new Map());
const ca = count(a.out), cb = count(b.out);
const onlyFull = (x, y) => [...x].filter(([e, n]) => (y.get(e) || 0) < n).map(([e]) => e);
const fullA = new Map(onlyFull(ca, cb).map((e) => [key(e), e])), fullB = new Map(onlyFull(cb, ca).map((e) => [key(e), e]));
const changed = [...fullA.keys()].filter((k) => fullB.has(k));
const removed = [...fullA.keys()].filter((k) => !fullB.has(k));
const added = [...fullB.keys()].filter((k) => !fullA.has(k));
const sameOrder = a.out.join('\n') === b.out.join('\n');
console.log(`${A}: ${a.out.length} entities, ${a.strings} strings; ${B}: ${b.out.length} entities, ${b.strings} strings`);
console.log(fullA.size || fullB.size
  ? `differ: ${changed.length} changed, ${removed.length} only in the first, ${added.length} only in the second`
  : `same entities, each byte-identical after naming string constants by content; ${sameOrder ? 'same order' : 'different order'}`);
for (const k of changed) {
  console.log(`  changed ${k}`);
  const la = fullA.get(k).split('\n'), lb = fullB.get(k).split('\n');
  for (let i = 0, shown = 0; i < Math.max(la.length, lb.length) && shown < 8; i++) {
    if (la[i] !== lb[i]) { console.log(`    ${i}< ${(la[i] || '').slice(0, 160)}\n    ${i}> ${(lb[i] || '').slice(0, 160)}`); shown++; }
  }
}
for (const k of removed) console.log(`  only in the first: ${k}`);
for (const k of added) console.log(`  only in the second: ${k}`);
process.exit(fullA.size || fullB.size ? 1 : 0);
