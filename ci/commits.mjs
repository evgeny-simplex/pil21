import fs from 'node:fs';
import { execFileSync } from 'node:child_process';

const [BASE] = process.argv.slice(2);
const git = (...a) => execFileSync('git', a, { encoding: 'utf8' }).trim();
const parents = git('rev-list', '--parents', '-n', '1', 'HEAD').split(' ');
const head = parents.length === 3 ? parents[2] : parents[0];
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
const lastMove = Math.max(lastAt('core'), lastAt('move'));
const out = {
  head,
  first: tested[0].sha,
  all: tested.map(row),
  arm32: arm < 0 ? [] : tested.slice(arm).map(row),
  android: arm < 0 ? [] : [...new Set([tested[arm], tested[lastMove], tested.at(-1)])].filter(Boolean).map(row),
  coverage: [...new Set([tested[at('test')], tested[lastMove], tested.at(-1)])].filter(Boolean).map(row),
  macos: [...new Set([tested[0], tested[lastMove], tested.at(-1)])].filter(Boolean).map(row),
  regen: firstCore < 0 ? null : { from: git('rev-parse', `${tested[firstCore].sha}^`), to: tested[lastMove].sha },
  stages: [],
};
if (firstCore >= 0) {
  const moved = [];
  tested.slice(firstCore, lastMove + 1).forEach((c, k, l) => {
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
