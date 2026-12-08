import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { readForms } from './lisp.mjs';

const args = process.argv.slice(2);
const discover = args[0] === '--discover' ? args.shift() && args.shift() : null;
const [TREE, PRODUCT, DIR, ...PREFIX] = args;
const here = path.dirname(fileURLToPath(import.meta.url));
const spec = JSON.parse(fs.readFileSync(path.join(here, 'libtests.json'), 'utf8'));
const prod = spec[PRODUCT];
const cwd = path.resolve(prod.cwd === 'tree' ? TREE : DIR);

const forms = [{ text: `(setq *PWD ${JSON.stringify(cwd)})`, key: null }];
for (const file of spec.files) {
  if (prod.skipFiles[file]) continue;
  const src = fs.readFileSync(path.join(TREE, file), 'utf8');
  const seen = new Map();
  for (const x of readForms(src)) {
    const text = src.slice(x.s, x.e);
    const first = text.split('\n')[0].trim();
    const n = (seen.get(first) || 0) + 1;
    seen.set(first, n);
    forms.push({ text, key: `${file}: ${first}${n > 1 ? ` [${n}]` : ''}`, file });
  }
}
const index = new Map(forms.map((f, n) => [f.key, n]));
fs.writeFileSync(path.join(DIR, 'tests.forms'), forms.map((f) => f.text + '\0').join(''));

function run(skip, trace) {
  const cmd = [...PREFIX, path.resolve(DIR, 'libtests'), path.resolve(DIR, 'tests.forms'), prod.load.join(' '), skip.join(' ')];
  const env = { ...process.env, HOME: path.resolve(DIR) };
  if (trace) env.LIBTESTS_TRACE = '1';
  const r = spawnSync(cmd[0], cmd.slice(1), { cwd, env, encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'pipe'], timeout: 120000 });
  r.stdout ??= '';
  r.stderr ??= '';
  const got = new Map();
  let count = -1;
  for (const l of r.stdout.split('\n')) {
    let x;
    if ((x = l.match(/^ERR (\d+) (.*)$/))) got.set(Number(x[1]), { outcome: 'fail', detail: x[2] });
    else if ((x = l.match(/^FAIL (\d+) (.*)$/))) got.set(Number(x[1]), { outcome: 'fail', detail: x[2] });
    else if ((x = l.match(/^SKIP (\d+)$/))) got.set(Number(x[1]), { outcome: 'skip' });
    else if ((x = l.match(/^FORMS (\d+)$/))) count = Number(x[1]);
  }
  const last = [...r.stderr.matchAll(/^RUN (\d+)$/gm)].pop();
  return { r, got, count, last: last ? Number(last[1]) : null };
}

if (discover) {
  const skip = [], stops = new Map();
  let res;
  for (let round = 0; round < 400; round++) {
    res = run(skip, true);
    if (res.count === forms.length && res.r.status === 0) break;
    if (res.last === null) throw new Error(`host stopped before any form: ${res.r.error || res.r.signal || res.r.status}\n${res.r.stderr.slice(-2000)}`);
    stops.set(res.last, res.r.error ? 'hang' : `stop ${res.r.signal || res.r.status}`);
    skip.push(res.last);
  }
  const out = forms.map((f, n) => (n === 0 ? null : { key: f.key, outcome: stops.get(n) || (res.got.get(n) || { outcome: 'pass' }).outcome, detail: (res.got.get(n) || {}).detail || '' })).filter(Boolean);
  fs.writeFileSync(discover, JSON.stringify(out, null, 1) + '\n');
  const tally = (o) => out.filter((x) => x.outcome === o).length;
  console.log(`${PRODUCT}: ${out.length} forms; pass ${tally('pass')}, fail ${tally('fail')}, stopped the host ${out.filter((x) => x.outcome.startsWith('stop') || x.outcome === 'hang').length}`);
  process.stdout.write(res.r.stderr.split('\n').filter((l) => !/^RUN \d+$/.test(l)).join('\n'));
  process.exit(0);
}

const listed = new Map();
const bad = [];
for (const e of prod.forms) {
  if (!index.has(e.key)) bad.push(`${e.key}: listed, names no form`);
  else listed.set(index.get(e.key), e);
}
const skip = [...listed].filter(([, e]) => e.outcome === 'skip').map(([n]) => n);
const { r, got, count } = run(skip, false);
process.stdout.write(r.stdout.split('\n').filter((l) => /^(ERR|FAIL) /.test(l)).map((l) => l.slice(0, 300)).join('\n') + '\n');
if (r.status !== 0) bad.push(`the host exited with ${r.error ? r.error.message : r.status ?? r.signal}`);
if (count !== forms.length) bad.push(`the host read ${count} forms of ${forms.length}`);
forms.forEach((f, n) => {
  if (n === 0) return;
  const want = listed.has(n) ? listed.get(n).outcome : 'pass', have = (got.get(n) || { outcome: 'pass' }).outcome;
  if (want !== have) bad.push(`${f.key}: ${have}, listed as ${want}`);
});
const tests = forms.slice(1);
const tally = (o) => tests.filter((f) => ((got.get(index.get(f.key)) || { outcome: 'pass' }).outcome) === o).length;
const files = spec.files.filter((f) => !prod.skipFiles[f]);
console.log(`${PRODUCT}: ${tests.length} forms of ${files.length} files of test/src, ${tally('pass')} pass, ${tally('fail')} fail and ${tally('skip')} skipped${bad.length ? '' : ', as ci/libtests.json lists'}`);
for (const [f, why] of Object.entries(prod.skipFiles)) console.log(`  file skipped: ${f}  -- ${why}`);
for (const b of bad) console.log(`DIFF ${b}`);
process.exit(bad.length ? 1 : 0);
