import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { readForms } from './lisp.mjs';

const [CORE, PRODUCT, DIR, ...PREFIX] = process.argv.slice(2);
const here = path.dirname(fileURLToPath(import.meta.url));
const spec = JSON.parse(fs.readFileSync(path.join(here, 'coretests.json'), 'utf8'))[PRODUCT];
const src = fs.readFileSync(CORE, 'utf8');
const forms = readForms(src).map((x) => src.slice(x.s, x.e));
const keys = forms.map((f) => f.split('\n')[0].trim());
const listed = new Map();
for (const e of spec.forms) {
  const n = keys.indexOf(e.form);
  if (n < 0 || keys.lastIndexOf(e.form) !== n) throw new Error(`${PRODUCT}: ${e.form} names ${n < 0 ? 'no' : 'more than one'} form of ${CORE}`);
  listed.set(n, e);
}
fs.writeFileSync(path.join(DIR, 'core.forms'), forms.map((f) => f + '\0').join(''));
const skip = [...listed].filter(([, e]) => e.outcome === 'skip').map(([n]) => n);
const cmd = [...PREFIX, './coretests', 'core.forms', spec.load.join(' '), skip.join(' ')];
const r = spawnSync(cmd[0], cmd.slice(1), { cwd: DIR, env: { ...process.env, HOME: DIR }, encoding: 'utf8', maxBuffer: 1 << 26 });
r.stdout ??= '';
process.stdout.write(r.stdout);
process.stderr.write(r.stderr ?? '');
const got = new Map();
let count = -1;
for (const l of r.stdout.split('\n')) {
  let x;
  if ((x = l.match(/^(ERR|FAIL) (\d+) /))) got.set(Number(x[2]), 'fail');
  else if ((x = l.match(/^SKIP (\d+)$/))) got.set(Number(x[1]), 'skip');
  else if ((x = l.match(/^FORMS (\d+)$/))) count = Number(x[1]);
}
const bad = [];
if (r.status !== 0) bad.push(`the host exited with ${r.error ? r.error.message : r.status ?? r.signal}`);
if (count !== forms.length) bad.push(`the host read ${count} forms of ${forms.length}`);
forms.forEach((f, n) => {
  const want = listed.has(n) ? listed.get(n).outcome : 'pass', have = got.get(n) || 'pass';
  if (want !== have) bad.push(`${keys[n]}: ${have}, listed as ${want}`);
});
const tally = (o) => forms.filter((_, n) => (got.get(n) || 'pass') === o).length;
console.log(`${PRODUCT}: ${forms.length} forms of ${CORE}, ${tally('pass')} pass, ${tally('fail')} fail and ${tally('skip')} skipped${bad.length ? '' : ', as ci/coretests.json lists'}`);
for (const [n, e] of listed) console.log(`  ${e.outcome}: ${keys[n]}  -- ${e.why}`);
for (const b of bad) console.log(`DIFF ${b}`);
process.exit(bad.length ? 1 : 0);
