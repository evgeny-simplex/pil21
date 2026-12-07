import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const [FNS, CORELIB, ...SPECS] = process.argv.slice(2);
const here = path.dirname(fileURLToPath(import.meta.url));
const iso = new Map(fs.readFileSync(path.join(here, 'isoc.txt'), 'utf8').split('\n').filter(Boolean).map((l) => l.split(' ').reverse()));
const core = new Set(fs.readFileSync(FNS, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' ')[0]));
const nm = (file, flag) => new Set(execFileSync('llvm-nm', [flag, '--format=just-symbols', file], { encoding: 'utf8' }).split('\n').filter(Boolean).map((s) => s.replace(/@.*$/, '')));
let bad = 0;

const coreUndef = [...nm(CORELIB, '--undefined-only')].sort(), coreDef = nm(CORELIB, '--defined-only');
const notIso = coreUndef.filter((s) => !iso.has(s));
bad += notIso.length;
console.log(`core/lib.c compiled alone: undefined ${coreUndef.map((s) => `${s} (${iso.get(s) || 'not ISO C'})`).join(', ') || 'none'}`);

function externals(ll) {
  const declared = new Set(), refs = new Set();
  let fn = null;
  for (const l of fs.readFileSync(ll, 'utf8').split('\n')) {
    let x;
    if ((x = l.match(/^declare [^@]*@("?)([^"(]+)\1\(/))) declared.add(x[2]);
    else if ((x = l.match(/^@("?)([^"\s]+)\1 = external /))) declared.add(x[2]);
    else if ((x = l.match(/^define [^@]*@("?)([^"(]+)\1\(/))) fn = core.has(x[2]) ? x[2] : null;
    else if (l === '}') fn = null;
    else if (fn) for (const m of l.matchAll(/@("([^"]+)"|[-\w$.]+)/g)) refs.add(m[2] || m[1]);
  }
  return [...refs].filter((s) => declared.has(s) && !s.startsWith('llvm.')).sort();
}

for (let k = 0; k < SPECS.length; k += 3) {
  const [label, ll, objs] = SPECS.slice(k, k + 3);
  const product = objs.split(',').map((o) => nm(o, '--defined-only')).reduce((a, b) => new Set([...a, ...b]));
  const groups = { 'ISO C': [], 'core/lib.c': [], [`${label}'s C`]: [], 'undefined elsewhere': [] };
  for (const s of externals(ll)) {
    if (iso.has(s)) groups['ISO C'].push(s);
    else if (coreDef.has(s)) groups['core/lib.c'].push(s);
    else if (product.has(s)) groups[`${label}'s C`].push(s);
    else groups['undefined elsewhere'].push(s);
  }
  bad += groups['undefined elsewhere'].length;
  console.log(`${label}: core functions call or read outside the generated code`);
  for (const [g, l] of Object.entries(groups)) if (l.length) console.log(`  ${g}: ${l.join(' ')}`);
}
process.exit(bad ? 1 : 0);
