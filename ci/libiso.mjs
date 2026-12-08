import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const [MODE, LIB] = process.argv.slice(2);
const here = path.dirname(fileURLToPath(import.meta.url));
const c11 = new Set(fs.readFileSync(path.join(here, 'isoc.txt'), 'utf8').split('\n').filter(Boolean).map((l) => l.split(' ')).filter(([std]) => std === 'C11').map(([, , name]) => name));
const imports = execFileSync('llvm-nm', ['-D', '--undefined-only', '-P', LIB], { encoding: 'utf8' }).split('\n').filter(Boolean).map((l) => l.split(' ')).filter(([, type]) => type === 'U').map(([name]) => name.replace(/@.*$/, '')).sort();
const other = imports.filter((s) => !c11.has(s));
console.log(`${LIB} imports ${imports.length} symbols: ${imports.join(' ')}`);
console.log(other.length ? `not ISO C11: ${other.join(' ')}` : 'each is an ISO C11 function or object (ci/isoc.txt)');
process.exit(MODE === 'check' && other.length ? 1 : 0);
