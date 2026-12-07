import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const [FROM, TO, STAGE = 'all'] = process.argv.slice(2);
const here = path.dirname(fileURLToPath(import.meta.url));
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'regen-'));
const tree = path.join(tmp, 'tree'), out = path.join(tmp, 'out');
fs.mkdirSync(tree);
execFileSync('sh', ['-c', `git archive ${FROM} | tar -x -C ${tree}`]);
execFileSync('node', [path.join(here, 'split.mjs'), tree, path.join(tree, 'picolisp-lib'), out, STAGE], { stdio: ['ignore', 'ignore', 'inherit'] });
const report = JSON.parse(fs.readFileSync(path.join(out, 'split.json'), 'utf8'));
const ls = (sha) => new Set(execFileSync('git', ['ls-tree', '-r', '--name-only', sha, '--', 'src', 'core', 'picolisp-lib'], { encoding: 'utf8' }).split('\n').filter(Boolean));
const show = (sha, f) => execFileSync('git', ['show', `${sha}:${f}`], { maxBuffer: 1 << 28 });
const before = ls(FROM), after = ls(TO);
const written = new Set(Object.keys(report.files).filter((f) => f !== 'split.json'));
const removed = new Set([...report.removed.pil.map((f) => 'src/' + f), ...report.removed.min.map((f) => 'picolisp-lib/src/' + f)]);
const bad = [];
for (const f of new Set([...before, ...after, ...written])) {
  const want = written.has(f) ? fs.readFileSync(path.join(out, f)) : removed.has(f) || !before.has(f) ? null : show(FROM, f);
  const got = after.has(f) ? show(TO, f) : null;
  if (want === null && got === null) continue;
  if (want === null) bad.push(`${f}: in ${TO.slice(0, 10)}, not generated`);
  else if (got === null) bad.push(`${f}: generated, not in ${TO.slice(0, 10)}`);
  else if (!want.equals(got)) bad.push(`${f}: differs from the generated file`);
}
for (const b of bad) console.log(b);
console.log(`stage ${STAGE}: core ${report.core} forms, ${report.cross.length} forward declarations, problems: ${report.problems.length + report.stageProblems.length}`);
console.log(bad.length ? `${bad.length} differences` : `src/, core/ and picolisp-lib/ at ${TO.slice(0, 10)} are what ci/split.mjs generates from ${FROM.slice(0, 10)}`);
process.exit(bad.length || report.problems.length || report.stageProblems.length ? 1 : 0);
