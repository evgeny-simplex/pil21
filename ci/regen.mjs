import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const [ORIG, MINLIB] = process.argv.slice(2).map((p) => path.resolve(p));
process.chdir(path.join(path.dirname(fileURLToPath(import.meta.url)), '..'));
const out = fs.mkdtempSync(path.join(os.tmpdir(), 'split-'));
execFileSync('node', ['split/split.mjs', ORIG, MINLIB, out], { stdio: ['ignore', 'ignore', 'inherit'] });
const report = JSON.parse(fs.readFileSync(path.join(out, 'split.json'), 'utf8'));
const bad = [];
const same = (a, b) => fs.existsSync(a) && fs.existsSync(b) && fs.readFileSync(a).equals(fs.readFileSync(b));
const walk = (dir, base = dir) => fs.readdirSync(dir, { withFileTypes: true }).flatMap((e) => {
  const p = path.join(dir, e.name);
  return e.isDirectory() ? walk(p, base) : [path.relative(base, p)];
});

const written = new Set(Object.keys(report.files).filter((f) => f !== 'split.json'));
const coreFiles = walk('core').map((f) => 'core/' + f);
for (const f of coreFiles) if (!written.has(f)) bad.push(`${f}: not generated`);
for (const f of written) if (!same(path.join(out, f), f)) bad.push(`${f}: differs from the generated file`);
if (!same(path.join(out, 'split.json'), 'split/partition.json')) bad.push('split/partition.json differs');
const trees = [
  { from: path.join(ORIG, 'src'), to: 'src', removed: report.removed.pil },
  { from: MINLIB, to: 'picolisp-lib', removed: report.removed.min.map((f) => 'src/' + f) },
];
for (const t of trees) {
  for (const f of walk(t.from)) {
    const rel = path.join(t.to, f);
    if (written.has(rel)) continue;
    if (t.removed.includes(f)) {
      if (fs.existsSync(rel)) bad.push(`${rel}: should be removed`);
    } else if (!same(path.join(t.from, f), rel)) bad.push(`${rel}: differs from ${path.join(t.from, f)}`);
  }
}
for (const f of walk('picolisp-lib')) {
  const rel = 'picolisp-lib/' + f;
  if (!written.has(rel) && !fs.existsSync(path.join(MINLIB, f))) bad.push(`${rel}: not in Minlib`);
}
for (const b of bad) console.log(b);
console.log(bad.length ? `${bad.length} differences` : `core/, src/ and picolisp-lib/ are what split/split.mjs generates from ${ORIG} and ${MINLIB}`);
process.exit(bad.length ? 1 : 0);
