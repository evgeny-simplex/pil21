import fs from 'node:fs';
import { readForms } from './lisp.mjs';

const [IN, OUT] = process.argv.slice(2);
const src = fs.readFileSync(IN, 'utf8');
fs.writeFileSync(OUT, readForms(src).map((x) => src.slice(x.s, x.e) + '\0').join(''));
