import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { readForms } from './lisp.mjs';

const args = process.argv.slice(2);
const discover = args[0] === '--discover' ? args.shift() && args.shift() : null;
const arch = args[0] === '--arch' ? args.shift() && args.shift() : null;
const [TREE, PRODUCT, DIR, ...PREFIX] = args;
const here = path.dirname(fileURLToPath(import.meta.url));
const spec = JSON.parse(fs.readFileSync(path.join(here, 'libtests.json'), 'utf8'));
const prod = spec[PRODUCT];
const cwd = path.resolve(prod.cwd === 'tree' ? TREE : DIR);
const quoted = (t) => '"' + t.replace(/[\\"^]/g, (c) => '\\' + c).replace(/\n/g, '^J').replace(/\t/g, '^I').replace(/\r/g, '^M') + '"';

const files = process.env.LIBTESTS_FILES ? process.env.LIBTESTS_FILES.split(' ') : spec.files;
const groups = files.map((file) => {
  const src = fs.readFileSync(path.join(TREE, file), 'utf8');
  const seen = new Map();
  const forms = readForms(src).map((x) => {
    const text = src.slice(x.s, x.e);
    const first = text.split('\n')[0].trim();
    const n = (seen.get(first) || 0) + 1;
    seen.set(first, n);
    return { text, key: `${file}: ${first}${n > 1 ? ` [${n}]` : ''}` };
  });
  return { file, forms };
});
const all = groups.flatMap((g) => g.forms);

function run(g, skip, trace) {
  const forms = path.resolve(DIR, 'tests.forms');
  fs.writeFileSync(forms, [`(setq *PWD ${quoted(cwd)})`, ...g.forms.map((f) => `(eval (any ${quoted(f.text)}))`)].map((t) => t + '\0').join(''));
  const cmd = [...PREFIX, path.resolve(DIR, 'libtests'), forms, prod.load.join(' '), skip.map((n) => n + 1).join(' ')];
  const env = { ...process.env, HOME: path.resolve(DIR) };
  if (trace) env.LIBTESTS_TRACE = '1';
  const r = spawnSync(cmd[0], cmd.slice(1), { cwd, env, encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'pipe'], timeout: 120000 });
  r.stdout ??= '';
  r.stderr ??= '';
  const got = new Map();
  let count = -1;
  for (const l of r.stdout.split('\n')) {
    let x;
    if ((x = l.match(/^(?:ERR|FAIL) (\d+) (.*)$/))) got.set(Number(x[1]) - 1, { outcome: 'fail', detail: x[2] });
    else if ((x = l.match(/^SKIP (\d+)$/))) got.set(Number(x[1]) - 1, { outcome: 'skip' });
    else if ((x = l.match(/^FORMS (\d+)$/))) count = Number(x[1]) - 1;
  }
  const last = [...r.stderr.matchAll(/^RUN (\d+)$/gm)].pop();
  return { r, got, count, last: last ? Number(last[1]) - 1 : null };
}

if (discover) {
  const out = [];
  for (const g of groups) {
    const skip = [], stops = new Map();
    let res;
    for (let round = 0; round < 200; round++) {
      res = run(g, skip, true);
      if (res.count === g.forms.length && res.r.status === 0) break;
      if (res.last === null || res.last < 0) throw new Error(`${g.file}: host stopped before any form: ${res.r.error || res.r.signal || res.r.status}\n${res.r.stderr.slice(-2000)}`);
      stops.set(res.last, res.r.error ? 'hang' : `stop ${res.r.signal || res.r.status}`);
      skip.push(res.last);
    }
    g.forms.forEach((f, n) => out.push({ key: f.key, outcome: stops.get(n) || (res.got.get(n) || { outcome: 'pass' }).outcome, detail: (res.got.get(n) || {}).detail || '' }));
  }
  fs.writeFileSync(discover, JSON.stringify(out, null, 1) + '\n');
  const tally = (o) => out.filter((x) => x.outcome === o).length;
  console.log(`${PRODUCT}: ${out.length} forms; pass ${tally('pass')}, fail ${tally('fail')}, stopped the host ${out.length - tally('pass') - tally('fail')}`);
  process.exit(0);
}

const listed = new Map(), bad = [];
for (const e of prod.forms.filter((e) => files.includes(e.key.split(':')[0]))) {
  if (!all.some((f) => f.key === e.key)) bad.push(`${e.key}: listed, names no form`);
  else if (!e.arch || e.arch.includes(arch)) listed.set(e.key, e);
}
const outcome = new Map();
for (const g of groups) {
  const skip = g.forms.map((f, n) => (listed.has(f.key) && listed.get(f.key).outcome === 'skip' ? n : -1)).filter((n) => n >= 0);
  const { r, got, count } = run(g, skip, false);
  process.stdout.write(r.stdout.split('\n').filter((l) => /^(ERR|FAIL) /.test(l)).map((l) => `${g.file} ${l.slice(0, 300)}`).join('\n') + '\n');
  if (r.status !== 0) bad.push(`${g.file}: the host exited with ${r.error ? r.error.message : r.status ?? r.signal}`);
  if (count !== g.forms.length) bad.push(`${g.file}: the host read ${count} forms of ${g.forms.length}`);
  g.forms.forEach((f, n) => outcome.set(f.key, (got.get(n) || { outcome: 'pass' }).outcome));
}
for (const f of all) {
  const want = listed.has(f.key) ? listed.get(f.key).outcome : 'pass', have = outcome.get(f.key);
  if (want !== have) bad.push(`${f.key}: ${have}, listed as ${want}`);
}
const tally = (o) => all.filter((f) => outcome.get(f.key) === o).length;
console.log(`${PRODUCT}: ${all.length} forms of ${files.length} files of test/src, ${tally('pass')} pass, ${tally('fail')} fail and ${tally('skip')} skipped${bad.length ? '' : ', as ci/libtests.json lists'}`);
for (const b of bad) console.log(`DIFF ${b}`);
process.exit(bad.length ? 1 : 0);
