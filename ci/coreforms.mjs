import fs from 'node:fs';
import { readForms } from './lisp.mjs';

const [IN, OUT, SECTIONS] = process.argv.slice(2);
const src = fs.readFileSync(IN, 'utf8');
const forms = readForms(src);
fs.writeFileSync(OUT, forms.map((x) => src.slice(x.s, x.e) + '\0').join(''));
if (SECTIONS) {
  const heads = [...src.matchAll(/^### (.*) ###$/gm)];
  const section = (x) => heads.filter((h) => h.index < x.s).pop()?.[1] ?? '';
  fs.writeFileSync(SECTIONS, forms.map((x, n) => `${n} ${section(x)}\n`).join(''));
}
