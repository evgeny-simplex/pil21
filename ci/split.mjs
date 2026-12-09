import fs from 'node:fs';
import path from 'node:path';
import { readForms, toText } from './lisp.mjs';
import { splitCSource } from './csplit.mjs';

const [PIL, MIN, OUT, STAGE = 'all'] = process.argv.slice(2);
const PRODUCTS = [
  { tag: 'pil', dir: PIL, out: 'src', core: '../core/' },
  { tag: 'min', dir: MIN, out: 'picolisp-lib/src', core: '../../core/' },
];
const FUNC = new Set(['fn', 'fwd', 'decl']);
const C_MOVES = ['pico.h', 'lib.c'];
const OWN = new Set(['decl:strdup']);

function names(x, acc, struct = false) {
  if (!x) return acc;
  if (x.t === 'atom') acc.add(x.v);
  else if (x.t === 'macro') names(x.x, acc);
  else if (x.t === 'list') {
    const head = x.items[0] && x.items[0].t === 'atom' ? x.items[0].v : '';
    if (struct) {
      for (const y of x.items.slice(2)) if (y.t === 'list') for (const z of y.items.slice(1)) names(z, acc);
      return acc;
    }
    const access = (head.endsWith(':') && head.length > 1) || (x.items[0] && x.items[0].t === 'list');
    x.items.forEach((y, k) => {
      if (head === 'fun' && k === 2) return;
      if (access && k === 1) {
        if (y.t === 'list') y.items.slice(1).forEach((z) => names(z, acc));
        else if (y.t !== 'atom') names(y, acc);
        return;
      }
      names(y, acc);
    });
    if (x.dot) names(x.dot, acc);
  }
  return acc;
}

function allAtoms(x, acc) {
  if (!x) return acc;
  if (x.t === 'atom') acc.add(x.v);
  else if (x.t === 'macro') allAtoms(x.x, acc);
  else if (x.t === 'list') { x.items.forEach((y) => allAtoms(y, acc)); if (x.dot) allAtoms(x.dot, acc); }
  return acc;
}

const isList = (x) => x && (x.t === 'list' || (x.t === 'atom' && x.v === 'NIL'));

function describe(node) {
  const head = node.t === 'list' && node.items[0] && node.items[0].t === 'atom' ? node.items[0].v.replace(/^(pico|llvm)~/, '') : '';
  const d = { head, defs: [], loads: node.t === 'list' && node.items[0] && node.items[0].t === 'atom' && (node.items[0].v === 'begin' || node.items[0].v === 'load') };
  if (head === 'symbols' || head === 'begin' || head === 'end' || head === 'load') { d.kind = 'directive'; return d; }
  if (head === 'de') {
    let it = node.items.slice(1);
    let ext = false;
    if (it[0] && it[0].t === 'atom' && it[0].v === 'T') { ext = true; it = it.slice(1); }
    let type = null;
    if (it.length >= 2 && !isList(it[1])) { type = toText(it[0]); it = it.slice(1); }
    d.name = it[0] ? toText(it[0]) : '';
    const args = it[1];
    d.kind = ext ? 'decl' : !isList(args) ? 'value' : it.length === 2 ? 'fwd' : 'fn';
    d.type = type;
    d.args = args;
    d.defs = [d.name];
    d.sig = (type || 'any') + ' ' + (args ? toText(args) : '');
    return d;
  }
  if (['inline', 'struct', 'var', 'array', 'str'].includes(head)) {
    d.kind = head;
    d.name = toText(node.items[1]);
    d.defs = [d.name];
    return d;
  }
  const entries = (it) => it.filter((e) => e.t === 'list' && e.items[0] && e.items[0].t === 'atom' && e.items[0].v !== 'NIL').map((e) => e.items[0].v);
  if (head === 'table') { d.kind = 'table'; d.name = toText(node.items[1]); d.defs = [d.name, ...entries(node.items.slice(2))]; return d; }
  if (head === 'symTab') { d.kind = 'symTab'; d.name = 'SymTab'; d.defs = ['SymTab', ...entries(node.items.slice(1))]; return d; }
  if (head === 'equ') { d.kind = 'equ'; d.defs = node.items.slice(1).filter((_, k) => k % 2 === 0).map(toText); d.name = d.defs.join(' '); return d; }
  d.kind = 'other';
  d.name = toText(node);
  return d;
}

function fileForms(src) {
  const raw = readForms(src);
  const lineStart = [0];
  for (let i = 0; i < src.length; i++) if (src[i] === '\n') lineStart.push(i + 1);
  const lineOf = (pos) => { let lo = 0, hi = lineStart.length - 1; while (lo < hi) { const mid = (lo + hi + 1) >> 1; if (lineStart[mid] <= pos) lo = mid; else hi = mid - 1; } return lo; };
  const out = [];
  for (let k = 0; k < raw.length; k++) {
    let f = raw[k];
    let s = f.s, e = f.e, node = f;
    if (f.t === 'list' && f.items.length === 1 && f.items[0].t === 'atom' && /^((pico|llvm)~)?local$/.test(f.items[0].v) && k + 1 < raw.length) {
      const g = raw[++k];
      e = g.e;
      out.push({ kind: 'local', head: 'local', defs: [], locals: g.t === 'list' ? g.items.map(toText) : [toText(g)], s, e, node: { t: 'list', items: [f, g] } });
      continue;
    }
    out.push({ ...describe(node), s, e, node });
  }
  for (const f of out) {
    f.text = src.slice(f.s, f.e);
    f.norm = toText(f.node);
    f.l0 = lineOf(f.s);
    f.l1 = lineOf(f.e - 1);
  }
  const lines = src.split('\n');
  out.forEach((f, i) => {
    const prevEnd = i ? out[i - 1].l1 : -1;
    let k = f.l0;
    while (k - 1 > prevEnd && /^\s*#/.test(lines[k - 1])) k--;
    f.lead = k;
    const rest = lines[f.l1].slice(f.e - lineStart[f.l1]);
    f.trail = /^\s*#/.test(rest) ? rest : '';
    f.alone = src.slice(lineStart[f.l0], f.s).trim() === '' && (f.trail || rest.trim() === '');
  });
  return { src, lines, lineStart, forms: out };
}

function product(p) {
  const files = new Map();
  const order = [];
  const read = (file) => {
    if (!files.has(file)) files.set(file, fileForms(fs.readFileSync(path.join(p.dir, 'src', file), 'utf8')));
    return files.get(file);
  };
  let section = 0;
  const add = (file) => {
    for (const f of read(file).forms) {
      const part = file === 'main.l' ? 'main.l#' + section : file;
      order.push({ ...f, file, part, product: p.tag });
      if (file === 'main.l' && f.loads) {
        section++;
        for (const x of f.node.items) if (x.t === 'str' && x.v.endsWith('.l')) add(x.v);
      }
    }
  };
  add('main.l');
  return { ...p, files, order };
}

const prods = PRODUCTS.map(product);
const [P, M] = prods;

const keyOf = (f) => (f.kind === 'local' || f.kind === 'directive' ? null : f.kind === 'other' ? 'other:' + f.norm : f.kind + ':' + f.name);
for (const p of prods) {
  p.index = new Map();
  p.defs = new Map();
  p.locals = new Set();
  for (const f of p.order) {
    const k = keyOf(f);
    if (k && !p.index.has(k)) p.index.set(k, f);
    for (const d of f.defs) if (!p.defs.has(d) || p.defs.get(d).kind === 'fwd') p.defs.set(d, f);
    if (f.kind === 'local') f.locals.forEach((a) => p.locals.add(a));
  }
}
const known = new Set([...P.defs.keys(), ...M.defs.keys()]);
for (const p of prods) for (const f of p.order) {
  const own = new Set(f.defs);
  f.refs = f.kind === 'local' || f.kind === 'directive' ? [] : [...names(f.node, new Set(), f.kind === 'struct')].filter((a) => known.has(a) && !own.has(a));
  f.atoms = allAtoms(f.node, new Set());
}

const leadOf = (file, f) => file.lines.slice(f.lead, f.l0).join('\n');
const textOf = (file, f) => file.src.slice(file.lineStart[f.l0], f.e) + f.trail;

const core = new Set();
const leadMoves = new Set();
const excluded = [];
for (const [k, p] of P.index) {
  const m = M.index.get(k);
  if (!m || p.norm !== m.norm) continue;
  const why = [];
  const one = p.refs.filter((a) => !(P.defs.has(a) && M.defs.has(a)));
  if (one.length) why.push('uses ' + one.join(' '));
  const loc = [...p.atoms].filter((a) => P.locals.has(a) !== M.locals.has(a));
  if (loc.length) why.push('local in one product: ' + loc.join(' '));
  if (p.kind === 'symTab') why.push('symbol table');
  if (OWN.has(k)) why.push('kept in each product by rule');
  if (p.part !== m.part) why.push('in ' + p.part + ' and ' + m.part);
  if (!p.alone || !m.alone) why.push('shares a line with another form');
  else if (textOf(P.files.get(p.file), p) !== textOf(M.files.get(m.file), m)) why.push('text or comments on its lines differ');
  if (why.length) excluded.push({ key: k, why });
  else {
    core.add(k);
    if (leadOf(P.files.get(p.file), p) === leadOf(M.files.get(m.file), m)) leadMoves.add(k);
  }
}
const firstMoved = (f) => (leadMoves.has(keyOf(f)) ? f.lead : f.l0);
function formBlock(file, f) {
  return file.lines.slice(firstMoved(f), f.l0).concat(textOf(file, f)).join('\n');
}

function needs(f, defs) {
  const out = new Set();
  const seen = new Set();
  const walk = (g) => {
    for (const a of g.refs) {
      const d = defs.get(a);
      if (!d) continue;
      if ((f.kind === 'symTab' || f.kind === 'table') && FUNC.has(d.kind)) continue;
      out.add(a);
      if (d.kind === 'inline' && !seen.has(a)) { seen.add(a); walk(d); }
    }
  };
  if (f.kind !== 'inline') walk(f);
  return out;
}
function check(order, declared = new Set()) {
  const defs = new Map();
  for (const f of order) for (const d of f.defs) if (!defs.has(d) || defs.get(d).kind === 'fwd') defs.set(d, f);
  const have = new Map([...declared].map((a) => [a, 'fwd']));
  const bad = [];
  for (const f of order) {
    for (const a of needs(f, defs)) {
      const d = defs.get(a);
      if (!(have.has(a) && (FUNC.has(d.kind) || have.get(a) !== 'fwd'))) bad.push({ form: keyOf(f), part: f.part, needs: a, kind: d.kind });
    }
    for (const d of f.defs) if (!have.has(d) || have.get(d) === 'fwd') have.set(d, f.kind);
  }
  return bad;
}
function sections(order) {
  const out = [];
  for (const f of order) {
    if (!out.length || out[out.length - 1].part !== f.part) out.push({ part: f.part, file: f.file, forms: [] });
    out[out.length - 1].forms.push(f);
  }
  return out;
}
const isCore = (f) => { const k = keyOf(f); return !!k && core.has(k); };
function compose(order, firsts, moved = null) {
  const out = [];
  for (const s of sections(order)) {
    if (moved && !moved.has(s.file)) { out.push(...s.forms); continue; }
    const c = s.forms.filter(isCore), o = s.forms.filter((f) => !isCore(f));
    out.push(...(firsts.get(s.part) === 'product' ? [...o, ...c] : [...c, ...o]));
  }
  return out;
}
const firsts = new Map();
for (const p of prods) for (const s of sections(p.order)) firsts.set(s.part, 'core');
for (let round = 0; round < 4; round++) {
  let changed = false;
  for (const p of prods) {
    for (const b of check(compose(p.order, firsts)).filter((b) => !FUNC.has(b.kind))) {
      if (firsts.get(b.part) === 'core') { firsts.set(b.part, 'product'); changed = true; }
    }
  }
  if (!changed) break;
}
const crossNames = new Set();
for (const p of prods) {
  const orig = new Set(check(p.order).map((b) => b.form + ' ' + b.needs));
  for (const b of check(compose(p.order, firsts))) if (FUNC.has(b.kind) && !orig.has(b.form + ' ' + b.needs)) crossNames.add(b.needs);
}
const cross = [];
const problems = [];
for (const a of crossNames) {
  const pd = P.defs.get(a), md = M.defs.get(a);
  if (!pd || !md) { problems.push(`${a}: defined in one product only, also before this split`); continue; }
  if (pd.sig !== md.sig) { problems.push(`${a}: signatures differ: ${pd.sig} / ${md.sig}`); continue; }
  cross.push(pd);
}
for (const p of prods) {
  const rest = check(compose(p.order, firsts), new Set(cross.map((f) => f.name)));
  const orig = new Set(check(p.order).map((b) => b.form + ' ' + b.needs));
  for (const b of rest) if (!orig.has(b.form + ' ' + b.needs)) problems.push(`${p.tag}: ${b.form} in ${b.part} needs ${b.needs} (${b.kind}) before it`);
}

const coreParts = new Set(P.order.filter(isCore).map((f) => f.file));
const allMoves = [...new Set(P.order.map((f) => f.file))].filter((f) => coreParts.has(f)).concat(C_MOVES);
const stage = STAGE === 'all'
  ? { decl: true, moved: new Set(allMoves), remove: true }
  : STAGE === 'scaffold' ? { decl: false, moved: new Set(), remove: false }
  : STAGE === 'decl' ? { decl: true, moved: new Set(), remove: false }
  : STAGE.startsWith('move:') ? { decl: true, moved: new Set(STAGE.slice(5).split(',')), remove: false }
  : null;
if (!stage) throw new Error(`unknown stage ${STAGE}`);
for (const f of stage.moved) if (!allMoves.includes(f)) throw new Error(`${f}: holds no core forms`);
const stageProblems = [];
for (const p of prods) {
  const orig = new Set(check(p.order).map((b) => b.form + ' ' + b.needs));
  for (const b of check(compose(p.order, firsts, stage.moved), new Set(stage.decl ? cross.map((f) => f.name) : []))) {
    if (!orig.has(b.form + ' ' + b.needs)) stageProblems.push(`${p.tag}: ${b.form} in ${b.part} needs ${b.needs} (${b.kind}) before it`);
  }
}

const fwdText = (f) => {
  const types = f.args.t === 'list' ? f.args.items.map((a) => (a.t === 'list' ? toText(a.items[0]) : 'any')) : [];
  return `(de ${f.type || 'any'} ${f.name} (${types.join(' ')}))`;
};

const coreName = (part) => (part.startsWith('main.l#') ? (part === 'main.l#1' ? 'main.l' : 'main' + part.slice(7) + '.l') : part);

function wrap(head, list) {
  const lines = [];
  let line = head + ' (';
  for (const a of list) {
    if (line.length + a.length + 1 > 72 && !line.endsWith('(')) { lines.push(line); line = ''; }
    line += (line && !line.endsWith('(') ? ' ' : '') + a;
  }
  lines.push(line + ')');
  return lines.join('\n');
}

function listForm(text, node, groups) {
  const first = node.items.find((x) => x.t === 'str' && x.v.endsWith('.l'));
  const prefix = text.slice(0, first.s - node.s);
  const nl = prefix.lastIndexOf('\n');
  const indent = nl < 0 ? '   ' : prefix.slice(nl + 1);
  const lines = [''];
  let col = nl < 0 ? prefix.length : indent.length;
  for (const g of groups.filter((g) => g.length)) {
    const t = g.map((x) => `"${x}"`).join(' ');
    if (lines[lines.length - 1] && col + 1 + t.length > 78) {
      lines.push(t);
      col = indent.length + t.length;
    } else {
      col += (lines[lines.length - 1] ? 1 : 0) + t.length;
      lines[lines.length - 1] += (lines[lines.length - 1] ? ' ' : '') + t;
    }
  }
  return prefix + lines.join('\n' + indent) + (nl >= 0 || lines.length > 1 ? ' )' : ')');
}

function cutLines(lines, drop) {
  const out = [];
  let seam = false;
  for (let k = 0; k < lines.length; k++) {
    if (drop.has(k)) { seam = true; continue; }
    const blank = lines[k].trim() === '';
    if (seam && blank && (!out.length || out[out.length - 1].trim() === '')) continue;
    if (!blank) seam = false;
    out.push(lines[k]);
  }
  while (seam && out.length > 1 && out[out.length - 1] === '' && out[out.length - 2].trim() === '') out.pop();
  return out;
}

const coreLocals = new Map();
for (const s of sections(P.order)) {
  const c = s.forms.filter(isCore);
  if (!c.length) continue;
  const used = new Set();
  for (const f of c) for (const a of f.atoms) used.add(a);
  const locs = [];
  for (const f of s.forms) if (f.kind === 'local') for (const a of f.locals) if (used.has(a) && !locs.includes(a)) locs.push(a);
  coreLocals.set(s.part, locs);
}

const ownParts = (p) => new Set(sections(p.order).filter((s) => s.forms.some((f) => keyOf(f) && !isCore(f))).map((s) => s.part));
const removed = {};
for (const p of prods) {
  const own = ownParts(p);
  removed[p.tag] = stage.remove ? [...p.files.keys()].filter((f) => f !== 'main.l' && !own.has(f)) : [];
}
const carried = new Map();
for (const name of removed.pil.filter((f) => removed.min.includes(f))) {
  const rest = (file) => file.lines.map((ln, l) => (file.forms.some((f) => isCore(f) && l >= firstMoved(f) && l <= f.l1) ? null : ln));
  const pr = rest(P.files.get(name)), mr = rest(M.files.get(name));
  if (pr.join('\n') !== mr.join('\n')) { problems.push(`${name}: the lines left in the products differ`); continue; }
  const forms = P.files.get(name).forms.filter(isCore);
  let block = [];
  pr.forEach((ln, l) => {
    if (l > 0 && ln !== null && /^\s*#/.test(ln)) { block.push(ln); return; }
    if (!block.length || (ln !== null && ln.trim() === '')) return;
    const next = forms.find((f) => firstMoved(f) >= l);
    if (!next) problems.push(`${name}: no form follows ${block.join(' ')}`);
    else carried.set(keyOf(next), [...(carried.get(keyOf(next)) || []), ...block]);
    block = [];
  });
  if (block.length) problems.push(`${name}: no form follows ${block.join(' ')}`);
}

const written = {};
const write = (rel, text) => {
  const full = path.join(OUT, rel);
  fs.mkdirSync(path.dirname(full), { recursive: true });
  fs.writeFileSync(full, text);
  written[rel] = text.split('\n').length;
};

const coreFiles = new Map();
for (const s of sections(P.order)) {
  const c = s.forms.filter(isCore);
  if (!c.length) continue;
  const file = P.files.get(s.file);
  const locs = coreLocals.get(s.part);
  const body = stage.moved.has(s.file)
    ? c.map((f, k) => (k && c[k - 1].file === f.file && c[k - 1].l1 + 1 === firstMoved(f) ? '\n' : k ? '\n\n' : '') + (carried.get(keyOf(f)) || []).map((l) => l + '\n').join('') + formBlock(file, f)).join('')
    : '';
  const name = coreName(s.part);
  coreFiles.set(s.part, name);
  const parts = [/^#/.test(file.lines[0]) ? file.lines[0] : '', "(symbols '(llvm))", locs.length ? wrap('(local)', locs) : '', body];
  write('core/' + name, parts.filter(Boolean).join('\n\n') + '\n');
}
if (stage.decl && cross.length) {
  const locs = cross.map((f) => f.name).filter((a) => P.locals.has(a));
  write('core/decl.l', "(symbols '(llvm))\n\n" + (locs.length ? wrap('(local)', locs) + '\n\n' : '') + cross.map(fwdText).join('\n') + '\n');
}

for (const p of prods) {
  const loadList = (file, coreDir = p.core) => {
    const c = coreFiles.has(file) ? [coreDir + coreFiles.get(file)] : [];
    const o = removed[p.tag].includes(file) ? [] : [file];
    const l = firsts.get(file) === 'product' ? [...o, ...c] : [...c, ...o];
    if (file === 'dec.l' && stage.decl && cross.length && coreDir === p.core) l.push(p.core + 'decl.l');
    return l;
  };
  for (const [name, file] of p.files) {
    if (removed[p.tag].includes(name)) continue;
    const drop = new Set();
    const replace = new Map();
    const insert = new Map();
    let section = 0;
    for (const f of file.forms) {
      if (isCore(f) && stage.moved.has(name)) {
        for (let l = firstMoved(f); l <= f.l1; l++) drop.add(l);
      } else if (name === 'main.l' && f.loads) {
        const strs = f.node.items.filter((x) => x.t === 'str' && x.v.endsWith('.l'));
        replace.set(f.l0, { l1: f.l1, text: listForm(f.text, f.node, strs.map((x) => loadList(x.v))) });
      } else if (name === 'main.l' && f.head === 'end' && f.node.items.some((x) => x.t === 'str' && x.v.endsWith('.c'))) {
        replace.set(f.l0, { l1: f.l1, text: file.lines.slice(f.l0, f.l1 + 1).join('\n').replace(f.text, f.text.slice(0, -1) + ` "${p.core}lib.c")`) });
      }
      if (name === 'main.l' && f.loads) {
        section++;
        const next = 'main.l#' + section;
        if (coreFiles.has(next)) insert.set(f.l1, `(load "${p.core}${coreFiles.get(next)}")`);
      }
    }
    if (!drop.size && !replace.size) continue;
    const lines = [];
    const dropped = new Set();
    for (let k = 0; k < file.lines.length; k++) {
      const r = replace.get(k);
      if (r) {
        lines.push(...r.text.split('\n'));
        k = r.l1;
      } else {
        if (drop.has(k)) dropped.add(lines.length);
        lines.push(file.lines[k]);
      }
      if (insert.has(k)) lines.push('', insert.get(k));
    }
    write(p.out + '/' + name, cutLines(lines, dropped).join('\n'));
  }
}

for (const name of ['ext.l', 'ht.l']) {
  const file = path.join(P.dir, 'src', name);
  if (!fs.existsSync(file)) continue;
  const src = fs.readFileSync(file, 'utf8');
  const f = fileForms(src).forms.find((g) => g.loads);
  const groups = f.node.items.filter((x) => x.t === 'str' && x.v.endsWith('.l')).map((x) => {
    const c = coreFiles.has(x.v) ? [P.core + coreFiles.get(x.v)] : [];
    const o = [x.v];
    return firsts.get(x.v) === 'product' ? [...o, ...c] : [...c, ...o];
  });
  write('src/' + name, src.slice(0, f.s) + listForm(f.text, f.node, groups) + src.slice(f.e));
}

const cKey = (i) => i.kind + ':' + i.name;
const cItems = (file) => {
  const src = fs.readFileSync(file, 'utf8');
  const items = splitCSource(src).items;
  const seen = new Set();
  for (const i of items) {
    if (i.kind !== 'comment' && seen.has(cKey(i))) problems.push(`${file}: ${cKey(i)} occurs twice`);
    seen.add(cKey(i));
  }
  return { src, lines: src.split('\n'), items };
};
const cBlock = (f, k) => {
  const prev = f.items[k - 1];
  return (prev && prev.kind === 'comment' && prev.endLine === f.items[k].startLine - 1 && prev.startLine > 1 ? prev.text + '\n' : '') + f.items[k].text;
};
const cCore = {};
const cMoved = { 'pico.h': stage.moved.has('pico.h'), 'lib.so.c': stage.moved.has('lib.c') };
const cExcluded = [];
const cOwn = { 'pico.h': ['define:T'], 'lib.so.c': ['include:"pico.h"', 'function:alignedAlloc'] };
for (const [name, own] of Object.entries(cOwn)) {
  const keep = (i) => !own.includes(cKey(i));
  const p = cItems(path.join(P.dir, 'src', name)), m = cItems(path.join(M.dir, 'src', name));
  const mm = new Map();
  m.items.forEach((i, k) => { if (i.kind !== 'comment') mm.set(cKey(i), cBlock(m, k)); });
  const items = [];
  p.items.forEach((i, k) => {
    if (i.kind === 'comment' || !keep(i) || !mm.has(cKey(i))) return;
    if (mm.get(cKey(i)) === cBlock(p, k)) items.push([cKey(i), cBlock(p, k)]);
    else if (mm.get(cKey(i)).replace(/\/\/.*$/gm, '').replace(/\s+/g, ' ').trim() === cBlock(p, k).replace(/\/\/.*$/gm, '').replace(/\s+/g, ' ').trim()) cExcluded.push(`${name} ${cKey(i)}: text or comments differ`);
  });
  cCore[name] = new Map(items);
  let text = '';
  let last = -1;
  if (cMoved[name]) p.items.forEach((i, k) => {
    if (!cCore[name].has(cKey(i)) || i.kind === 'comment') return;
    const prev = p.items[k - 1];
    const lead = prev && prev.kind === 'comment' && prev.endLine === i.startLine - 1 && prev.startLine > 1;
    const start = lead ? prev.startLine : i.startLine;
    text += (last < 0 ? '' : last + 1 === start ? '\n' : '\n\n') + (lead ? prev.text + '\n' : '') + i.text;
    last = i.endLine;
  });
  const head = /^\/\//.test(p.lines[0]) ? p.lines[0] : '';
  write('core/' + (name === 'pico.h' ? 'pico.h' : 'lib.c'), [head, text].filter(Boolean).join('\n\n') + '\n');
}
const cProduct = (dir, out, name, coreName, coreRel) => {
  const f = cItems(path.join(dir, 'src', name));
  const drop = new Set();
  f.items.forEach((i, k) => {
    if (i.kind === 'comment' || !cCore[coreName].has(cKey(i))) return;
    if (cCore[coreName].get(cKey(i)) !== cBlock(f, k)) { problems.push(`${out}/${name} ${cKey(i)}: differs from core`); return; }
    if (!cMoved[coreName]) return;
    for (let l = i.startLine; l <= i.endLine; l++) drop.add(l - 1);
    const prev = f.items[k - 1];
    if (prev && prev.kind === 'comment' && prev.endLine === i.startLine - 1 && prev.startLine > 1) for (let l = prev.startLine; l <= prev.endLine; l++) drop.add(l - 1);
  });
  const lines = [];
  const dropped = new Set();
  f.lines.forEach((ln, k) => {
    if (drop.has(k)) dropped.add(lines.length);
    lines.push(ln);
    if (/^#include "pico\.h"/.test(ln) && coreName === 'lib.so.c') lines.push(`#include "${coreRel}lib.c"`);
    if (k === 0 && coreName === 'pico.h') lines.push('', `#include "${coreRel}pico.h"`);
  });
  write(out + '/' + name, cutLines(lines, dropped).join('\n'));
};
for (const p of prods) {
  cProduct(p.dir, p.out, 'pico.h', 'pico.h', p.core);
  cProduct(p.dir, p.out, 'lib.so.c', 'lib.so.c', p.core);
}
cProduct(P.dir, P.out, 'lib.c', 'lib.so.c', P.core);

for (const p of prods) {
  for (const name of fs.readdirSync(path.join(p.dir, 'src')).filter((f) => /^Makefile/.test(f)).sort()) {
    let text = fs.readFileSync(path.join(p.dir, 'src', name), 'utf8');
    const edit = (re, fn, what) => {
      if (!re.test(text)) { problems.push(`${p.tag} ${name}: no ${what}`); return; }
      text = text.replace(re, fn);
    };
    if (stage.remove) edit(/^SRC = (.*)$/m, (_, l) => 'SRC = ' + l.split(/\s+/).filter((f) => !removed[p.tag].includes(f)).join(' '), 'SRC line');
    edit(/^INC = (.*)$/m, (_, l) => `INC = ${l} $(wildcard ${p.core}*.l)`, 'INC line');
    if (/^lib\.so\.bc:/m.test(text)) edit(/^(lib\.so\.bc: pico\.h lib\.so\.c)$/m, (_, l) => `${l} ${p.core}pico.h ${p.core}lib.c`, 'lib.so.bc rule');
    if (p.tag === 'pil') edit(/^(lib\.bc: pico\.h lib\.c)$/m, (_, l) => `${l} ${p.core}pico.h ${p.core}lib.c`, 'lib.bc rule');
    write(p.out + '/' + name, text);
  }
}

function meanings(p) {
  const m = new Map();
  for (const f of p.order) {
    if (f.kind === 'equ') {
      const it = f.node.items.slice(1);
      for (let k = 0; k + 1 < it.length; k += 2) if (!m.has(toText(it[k]))) m.set(toText(it[k]), { kind: 'equ', v: toText(it[k + 1]) });
    } else if (f.kind === 'symTab' || f.kind === 'table') {
      const it = f.node.items.slice(f.kind === 'table' ? 2 : 1);
      let prefix = '';
      it.forEach((e, k) => {
        if (e.t === 'list' && e.items[0] && e.items[0].t === 'atom' && !m.has(e.items[0].v)) m.set(e.items[0].v, { kind: f.kind, v: k + ' ' + toText(e) + (f.kind === 'symTab' ? prefix : '') });
        prefix += ' ' + toText(e);
      });
    } else {
      for (const d of f.defs) if (!m.has(d) || m.get(d).kind === 'fwd') m.set(d, { kind: f.kind, v: FUNC.has(f.kind) ? f.sig : f.norm });
    }
  }
  return m;
}
const PMean = meanings(P), MMean = meanings(M);
const differs = {};
for (const k of core) {
  const kinds = new Set(P.index.get(k).refs.filter((a) => PMean.has(a) && MMean.has(a) && PMean.get(a).v !== MMean.get(a).v).map((a) => PMean.get(a).kind));
  for (const kd of kinds) differs[kd] = (differs[kd] || 0) + 1;
  if (kinds.size) differs.forms = (differs.forms || 0) + 1;
}

const count = (pred) => [...P.index.keys()].filter(pred).length;
const report = {
  stage: STAGE,
  moves: allMoves,
  pil: { forms: P.index.size, own: P.index.size - core.size },
  min: { forms: M.index.size, own: M.index.size - core.size },
  core: core.size,
  changed: count((k) => M.index.has(k) && P.index.get(k).norm !== M.index.get(k).norm),
  pilOnly: count((k) => !M.index.has(k)),
  minOnly: [...M.index.keys()].filter((k) => !P.index.has(k)).length,
  excluded,
  cExcluded,
  cOwn,
  carried: Object.fromEntries(carried),
  coreUsingDifferentDefinitions: differs,
  firsts: Object.fromEntries([...firsts].filter(([, v]) => v === 'product')),
  cross: cross.map(fwdText),
  problems,
  stageProblems,
  removed,
  files: written,
  coreKeys: [...core],
  changedKeys: [...P.index.keys()].filter((k) => M.index.has(k) && P.index.get(k).norm !== M.index.get(k).norm),
  cCoreKeys: Object.fromEntries(Object.entries(cCore).map(([n, m]) => [n, [...m.keys()]])),
};
write('split.json', JSON.stringify(report, null, 1) + '\n');
console.log(JSON.stringify({ ...report, files: Object.keys(written).length, coreKeys: report.coreKeys.length, changedKeys: report.changedKeys.length }, null, 1));
