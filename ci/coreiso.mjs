import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { readForms, toText } from './lisp.mjs';

const [TREE, FNS, CORELIB, ...SPECS] = process.argv.slice(2);
const here = path.dirname(fileURLToPath(import.meta.url));
const iso = new Map(fs.readFileSync(path.join(here, 'isoc.txt'), 'utf8').split('\n').filter(Boolean).map((l) => {
  const [std, header, name] = l.split(' ');
  return [name, { std, header }];
}));
const isoText = (s) => (iso.has(s) ? `${iso.get(s).header}, ${iso.get(s).std}` : 'not ISO C');
const core = new Set(fs.readFileSync(FNS, 'utf8').split('\n').filter(Boolean).map((l) => l.split(' ')[0]));
const nm = (file, flag) => new Set(execFileSync('llvm-nm', [flag, '--format=just-symbols', file], { encoding: 'utf8' }).split('\n').filter(Boolean).map((s) => s.replace(/@.*$/, '')));
let bad = 0;

const coreUndef = [...nm(CORELIB, '--undefined-only')].sort(), coreDef = nm(CORELIB, '--defined-only');
const notIso = coreUndef.filter((s) => !iso.has(s) || iso.get(s).std !== 'C11');
bad += notIso.length;
console.log(`core/lib.c, compiled alone as ISO C11: undefined ${coreUndef.map((s) => `${s} (${isoText(s)})`).join(', ') || 'none'}`);

const decls = [];
for (const f of fs.readdirSync(path.join(TREE, 'core')).filter((f) => f.endsWith('.l')).sort()) {
  for (const x of readForms(fs.readFileSync(path.join(TREE, 'core', f), 'utf8'))) {
    if (x.t !== 'list' || !x.items[0] || x.items[0].v !== 'de' || !x.items[1] || x.items[1].v !== 'T') continue;
    decls.push({ name: toText(x.items[3]), file: `core/${f}`, line: x.l });
  }
}

function module(ll) {
  const declared = new Set(), calls = new Map();
  let fn = null;
  for (const l of fs.readFileSync(ll, 'utf8').split('\n')) {
    let x;
    if ((x = l.match(/^declare [^@]*@("?)([^"(]+)\1\(/))) declared.add(x[2]);
    else if ((x = l.match(/^@("?)([^"\s]+)\1 = external /))) declared.add(x[2]);
    else if ((x = l.match(/^define [^@]*@("?)([^"(]+)\1\(/))) fn = x[2];
    else if (l === '}') fn = null;
    else if (fn) for (const m of l.matchAll(/@("([^"]+)"|[-\w$.]+)/g)) {
      const s = m[2] || m[1];
      if (!calls.has(s)) calls.set(s, new Set());
      calls.get(s).add(fn);
    }
  }
  return { declared, calls };
}

const mods = [];
for (let k = 0; k < SPECS.length; k += 3) {
  const [label, ll, objs] = SPECS.slice(k, k + 3);
  mods.push({ label, ...module(ll), c: objs.split(',').map((o) => nm(o, '--defined-only')).reduce((a, b) => new Set([...a, ...b])) });
}

console.log(`External declarations in core/ (${decls.length}), as each module declares and calls them:`);
for (const d of decls) {
  const where = coreDef.has(d.name) ? 'core/lib.c' : iso.has(d.name) ? isoText(d.name) : null;
  const defs = mods.filter((m) => m.c.has(d.name)).map((m) => m.label);
  const kind = where || (defs.length ? `C of ${defs.join(', ')}` : 'defined nowhere');
  if (kind === 'defined nowhere' || (iso.has(d.name) && iso.get(d.name).std !== 'C11')) bad++;
  const uses = mods.map((m) => {
    const by = [...(m.calls.get(d.name) || [])].sort();
    const inCore = by.filter((f) => core.has(f)), own = by.filter((f) => !core.has(f));
    return `${m.label}: ${m.declared.has(d.name) ? 'declared' : 'not declared'}; called by core ${inCore.join(' ') || 'none'}, by its own ${own.join(' ') || 'none'}`;
  });
  console.log(`  ${d.name} (${d.file}:${d.line}): ${kind}\n    ${uses.join('\n    ')}`);
}
const c23 = decls.filter((d) => iso.has(d.name) && iso.get(d.name).std !== 'C11').map((d) => d.name);
console.log(`Declared in core/, ISO C only since C23: ${c23.join(' ') || 'none'}`);

for (const m of mods) {
  const groups = { 'ISO C11': [], 'ISO C, since C23': [], 'core/lib.c': [], [`${m.label}'s C`]: [], 'defined elsewhere': [] };
  const ext = [...m.calls].filter(([s, by]) => m.declared.has(s) && !s.startsWith('llvm.') && [...by].some((f) => core.has(f))).map(([s]) => s).sort();
  for (const s of ext) {
    if (iso.has(s)) groups[iso.get(s).std === 'C11' ? 'ISO C11' : 'ISO C, since C23'].push(s);
    else if (coreDef.has(s)) groups['core/lib.c'].push(s);
    else if (m.c.has(s)) groups[`${m.label}'s C`].push(s);
    else groups['defined elsewhere'].push(s);
  }
  bad += groups['defined elsewhere'].length + groups['ISO C, since C23'].length;
  console.log(`${m.label}: core functions call or read outside the generated code`);
  for (const [g, l] of Object.entries(groups)) if (l.length) console.log(`  ${g}: ${l.join(' ')}`);
}
process.exit(bad ? 1 : 0);
