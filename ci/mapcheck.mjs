import fs from 'node:fs';
import path from 'node:path';

const [P, X, MODE = 'report'] = process.argv.slice(2);
const read = (tree) => {
  const m = new Map();
  for (const l of fs.readFileSync(path.join(tree, 'lib/map'), 'utf8').split('\n')) {
    const x = l.match(/^(\S+) \((\d+) "@src\/([^"]+)" llvm pico\)$/);
    if (x) m.set(x[1], { line: Number(x[2]), file: path.normalize(path.join('src', x[3])) });
  }
  return m;
};
const lines = new Map();
const lineOf = (tree, { file, line }) => {
  const k = tree + ':' + file;
  if (!lines.has(k)) lines.set(k, fs.existsSync(path.join(tree, file)) ? fs.readFileSync(path.join(tree, file), 'utf8').split('\n') : []);
  return lines.get(k)[line - 1];
};
const a = read(P), b = read(X);
const gone = [...a.keys()].filter((k) => !b.has(k));
const added = [...b.keys()].filter((k) => !a.has(k));
let same = 0, moved = 0;
const bad = [];
for (const [k, v] of a) {
  if (!b.has(k)) continue;
  const w = b.get(k);
  if (v.file === w.file && v.line === w.line) { same++; continue; }
  moved++;
  if (lineOf(P, v) !== lineOf(X, w)) bad.push(`${k}: ${v.file}:${v.line} -> ${w.file}:${w.line}, the line differs`);
}
console.log(`lib/map: ${a.size} and ${b.size} symbols; ${same} at the same place, ${moved} elsewhere with the same line, ${bad.length} elsewhere with another line, ${gone.length} gone, ${added.length} added`);
for (const k of gone.slice(0, 20)) console.log('  gone  ' + k);
for (const k of added.slice(0, 20)) console.log('  added ' + k);
for (const s of bad.slice(0, 20)) console.log('  ' + s);
if (MODE === 'equal' && (gone.length || added.length || bad.length)) process.exit(1);
