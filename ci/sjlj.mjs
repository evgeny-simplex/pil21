import { execFileSync } from 'node:child_process';

const [WITH, WITHOUT] = process.argv.slice(2);
const dyn = (file, flag) => new Set(execFileSync('llvm-nm', ['-D', flag, '--format=just-symbols', file], { encoding: 'utf8' }).split('\n').filter(Boolean).map((s) => s.replace(/@.*$/, '')));
const minus = (a, b) => [...a].filter((s) => !b.has(s)).sort();
const ex = [dyn(WITH, '--defined-only'), dyn(WITHOUT, '--defined-only')], im = [dyn(WITH, '--undefined-only'), dyn(WITHOUT, '--undefined-only')];
const exAdded = minus(ex[0], ex[1]), exGone = minus(ex[1], ex[0]), imAdded = minus(im[0], im[1]), imGone = minus(im[1], im[0]);
console.log(`${WITH}: ${ex[0].size} exported, ${im[0].size} imported; without core/arm32.c: ${ex[1].size} exported, ${im[1].size} imported`);
console.log(`  exported only with core/arm32.c: ${exAdded.join(' ') || 'none'}; only without: ${exGone.join(' ') || 'none'}`);
console.log(`  imported only with core/arm32.c: ${imAdded.join(' ') || 'none'}; only without: ${imGone.join(' ') || 'none'}`);
const ok = !exAdded.length && !exGone.length && !imAdded.length && imGone.join(' ') === 'longjmp setjmp' && !im[0].has('setjmp') && !im[0].has('longjmp');
console.log(ok ? '  libc\'s setjmp and longjmp are not imported, and nothing else changes' : '  DIFF: expected only setjmp and longjmp to leave the imports');
process.exit(ok ? 0 : 1);
