import fs from 'node:fs';

const [LL, STUBS] = process.argv.slice(2);
const text = fs.readFileSync(LL, 'utf8');
const names = [...fs.readFileSync(STUBS, 'utf8').matchAll(/^\(de (?:\S+ )?([A-Za-z_]\w*) \(/gm)].map((m) => m[1]);
let bad = 0;
for (const name of names) {
  const m = text.match(new RegExp(`^define [^@]*@${name}\\(.*\\{\\n[\\s\\S]*?^\\}$`, 'm'));
  if (!m) { console.log(`${name}: no definition in ${LL}`); bad++; continue; }
  const calls = m[0].split('\n').filter((l) => /^\s+[^;].*\bcall\b/.test(l)).map((l) => (l.match(/\bcall [^@%(]*(@[^\s(]+)\(/) || [, l.trim()])[1]);
  const other = calls.filter((c) => c !== '@err');
  console.log(`== ${name}: calls ${calls.length ? calls.join(' ') : 'nothing'}`);
  console.log(m[0].split('\n').filter((l) => !/^\s*;/.test(l)).join('\n'));
  if (other.length) { console.log(`${name} calls ${other.join(' ')}, not only @err`); bad++; }
}
console.log(bad ? 'a stub calls more than err' : `the ${names.length} stubs call nothing, or only err, which raises a Lisp error`);
process.exit(bad ? 1 : 0);
