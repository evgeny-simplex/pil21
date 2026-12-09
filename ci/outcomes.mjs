import fs from 'node:fs';

const [A, B, LA = 'Minlib 26.8.6', LB = 'picolisp-lib'] = process.argv.slice(2);
const read = (f) => new Map(JSON.parse(fs.readFileSync(f, 'utf8')).map((x) => [x.key, x.outcome]));
const a = read(A), b = read(B);
const tally = (m) => [...m.values()].reduce((t, o) => ({ ...t, [o]: (t[o] || 0) + 1 }), {});
console.log(`${LA}: ${a.size} forms ${JSON.stringify(tally(a))}`);
console.log(`${LB}: ${b.size} forms ${JSON.stringify(tally(b))}`);
const keys = [...new Set([...a.keys(), ...b.keys()])];
const diff = keys.filter((k) => a.get(k) !== b.get(k));
console.log(`forms with another outcome: ${diff.length}`);
for (const k of diff) console.log(`  ${a.get(k) || '-'} -> ${b.get(k) || '-'}  ${k.slice(0, 160)}`);
