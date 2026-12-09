import fs from 'node:fs';

const [A, B, EXPECTED] = process.argv.slice(2);

function entities(file) {
  const text = fs.readFileSync(file, 'utf8');
  const strings = new Map();
  for (const m of text.matchAll(/^(@\$\d+) = private constant (.*)$/gm)) strings.set(m[1], m[2]);
  const renamed = text.replace(/@\$\d+\b/g, (s) => (strings.has(s) ? `@<${strings.get(s)}>` : s));
  const lines = renamed.split('\n');
  const out = new Map();
  for (let k = 0; k < lines.length; k++) {
    const l = lines[k];
    if (l.trim() === '') continue;
    let end = k;
    if (l.startsWith('define ')) while (end < lines.length - 1 && lines[end] !== '}') end++;
    else if (/^@\S+ = .*\[$/.test(l)) while (end < lines.length - 1 && !lines[end].startsWith(']') && !(end > k && lines[end].trimEnd().endsWith(']'))) end++;
    const e = lines.slice(k, end + 1).join('\n');
    const f = l.match(/^(define|declare) .*?(@"[^"]+"|@[^\s(]+)\(/);
    const g = l.match(/^(@<[^>]*>|@[^\s=]+) = /);
    const key = f ? `${f[1]} ${f[2]}` : g ? (g[1].startsWith('@<') ? `string ${g[1].slice(2, -1)}` : `global ${g[1]}`) : l.slice(0, 100);
    out.set(key, (out.get(key) || []).concat(e));
    k = end;
  }
  return out;
}

const a = entities(A), b = entities(B);
const found = [];
for (const k of new Set([...a.keys(), ...b.keys()])) {
  const x = (a.get(k) || []).join('\n'), y = (b.get(k) || []).join('\n');
  if (x === y) continue;
  found.push(`${!a.has(k) ? 'added' : !b.has(k) ? 'removed' : 'changed'} ${k}`);
}
found.sort();
console.log(`${A}: ${a.size} entities; ${B}: ${b.size} entities; ${found.length} differ`);
for (const f of found) console.log(`  ${f}`);
if (!EXPECTED) process.exit(0);
const want = fs.readFileSync(EXPECTED, 'utf8').split('\n').filter((l) => l && !l.startsWith('#')).sort();
const missing = want.filter((w) => !found.includes(w)), extra = found.filter((f) => !want.includes(f));
for (const m of missing) console.log(`EXPECTED, NOT FOUND: ${m}`);
for (const e of extra) console.log(`FOUND, NOT EXPECTED: ${e}`);
console.log(missing.length || extra.length ? `the differences are not the expected ${want.length}` : `exactly the expected ${want.length} entities differ`);
process.exit(missing.length || extra.length ? 1 : 0);
