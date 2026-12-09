import fs from 'node:fs';
import { execFileSync } from 'node:child_process';

const [BASE] = process.argv.slice(2);
const git = (...a) => execFileSync('git', a, { encoding: 'utf8' }).trim();
const stack = JSON.parse(fs.readFileSync('ci/stack.json', 'utf8'));
const ref = (branch) => git('rev-parse', `origin/${branch}`);
const head = ref(stack.prs[stack.prs.length - 1].branch);
const commits = git('rev-list', '--reverse', `${BASE}..${head}`).split('\n').map((sha, k) => ({
  sha,
  n: String(k + 1).padStart(2, '0'),
  subject: git('show', '-s', '--format=%s', sha),
  paths: git('show', '--format=', '--name-only', sha).split('\n').filter(Boolean),
}));
const scope = (c) => c.subject.replace(/:.*/, '');
const tested = commits.filter((c) => c.paths.some((p) => !/^(ci|\.github)\//.test(p)));
const at = (s) => tested.findIndex((c) => scope(c) === s);
const lastAt = (s) => tested.map(scope).lastIndexOf(s);
const row = ({ sha, n, subject }) => ({ sha, n, subject, scope: subject.replace(/:.*/, '') });
const arm = lastAt('arm32');
const firstCore = at('core');
let extEnd = firstCore;
while (extEnd >= 0 && extEnd + 1 < tested.length && ['core', 'move'].includes(scope(tested[extEnd + 1]))) extEnd++;
const last = tested.length - 1;
const pick = (...ks) => [...new Set(ks.filter((k) => k >= 0))].sort((a, b) => a - b).map((k) => tested[k]);
const out = {
  head,
  first: tested[at('minlib')].sha,
  all: tested.map(row),
  arm32: arm < 0 ? [] : tested.slice(arm).map(row),
  android: arm < 0 ? [] : pick(arm, last).map(row),
  coverage: pick(at('test'), firstCore - 1, extEnd, last).map((c) => ({ ...row(c), core: tested.indexOf(c) <= extEnd ? tested[extEnd].sha : c.sha })),
  macos: pick(0, firstCore - 1, extEnd, last).map(row),
  regen: firstCore < 0 ? null : { from: git('rev-parse', `${tested[firstCore].sha}^`), to: tested[extEnd].sha },
  stages: [],
  stack: [
    ...stack.checks.map((c) => ({ name: c.name, base: c.base, head: c.head, expect: c.expect.join(' ') })),
    ...stack.prs.map((p, k) => ({ name: `PR ${p.pr} ${p.branch}`, base: k ? ref(stack.prs[k - 1].branch) : git('rev-parse', BASE), head: ref(p.branch), expect: p.expect.join(' ') })),
  ],
};
if (firstCore >= 0) {
  const moved = [];
  tested.slice(firstCore, extEnd + 1).forEach((c, k, l) => {
    const m = c.subject.match(/^move: shared (?:forms|items) of (\S+)/);
    if (m) moved.push(m[1]);
    const stage = k === l.length - 1 ? 'all' : m ? 'move:' + moved.join(',') : k === 0 ? 'scaffold' : 'decl';
    out.stages.push({ sha: c.sha, n: c.n, stage });
  });
}
for (const c of commits) console.log(`${c.n} ${c.sha.slice(0, 10)} ${tested.includes(c) ? 'tested ' : 'ci only'} ${c.subject}`);
if (process.env.GITHUB_OUTPUT) {
  for (const [k, v] of Object.entries(out)) fs.appendFileSync(process.env.GITHUB_OUTPUT, `${k}=${typeof v === 'string' ? v : JSON.stringify(v)}\n`);
}
fs.writeFileSync('commits.json', JSON.stringify(out, null, 1) + '\n');
