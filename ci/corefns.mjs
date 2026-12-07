import { execFileSync } from 'node:child_process';
import { readForms, toText } from './lisp.mjs';

const [SHA] = process.argv.slice(2);
const git = (...a) => execFileSync('git', a, { encoding: 'utf8', maxBuffer: 1 << 28 });
const isList = (x) => x && (x.t === 'list' || (x.t === 'atom' && x.v === 'NIL'));
const out = [];
for (const f of git('ls-tree', '--name-only', SHA, 'core/').split('\n').filter((f) => f.endsWith('.l'))) {
  for (const x of readForms(git('show', `${SHA}:${f}`))) {
    if (x.t !== 'list' || !x.items[0] || x.items[0].t !== 'atom' || x.items[0].v !== 'de') continue;
    let it = x.items.slice(1);
    if (it[0] && it[0].t === 'atom' && it[0].v === 'T') continue;
    if (it.length >= 2 && !isList(it[1])) it = it.slice(1);
    if (isList(it[1]) && it.length > 2) out.push(`${toText(it[0])} ${f}:${x.l}`);
  }
}
console.log(out.join('\n'));
