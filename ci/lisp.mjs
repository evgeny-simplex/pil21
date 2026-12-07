const DELIM = new Set([' ', '\t', '\n', '\r', '"', "'", '(', ')', ',', '[', ']', '`', '{', '}', '~']);

export function readForms(src) {
  let i = 0;
  let line = 1;
  const n = src.length;
  const get = () => { const c = src[i++]; if (c === '\n') line++; return c; };

  function skip() {
    for (;;) {
      while (i < n && src[i] <= ' ') get();
      if (i >= n) return;
      if (src[i] !== '#') return;
      get();
      if (src[i] === '{') {
        get();
        let depth = 0;
        for (;;) {
          if (i >= n) return;
          const c = get();
          if (c === '#' && src[i] === '{') { get(); depth++; }
          else if (c === '}' && src[i] === '#') { get(); if (--depth < 0) break; }
        }
      } else {
        while (i < n && src[i] !== '\n') get();
      }
    }
  }

  function readAtom() {
    const start = i, sline = line;
    let text = '';
    if (src[i] === '\\') { get(); text += get(); }
    else text += get();
    while (i < n && (src[i] === '~' || !DELIM.has(src[i]))) {
      if (src[i] === '\\') { get(); text += get(); }
      else text += get();
    }
    return { t: 'atom', v: text, s: start, e: i, l: sline };
  }

  function readString() {
    const start = i, sline = line;
    get();
    let text = '';
    while (i < n && src[i] !== '"') {
      if (src[i] === '\\') { get(); text += '\\' + get(); }
      else if (src[i] === '^') { get(); text += '^' + get(); }
      else text += get();
    }
    get();
    return { t: 'str', v: text, s: start, e: i, l: sline };
  }

  function readExt() {
    const start = i, sline = line;
    let text = get();
    while (i < n && src[i] !== '}') text += get();
    text += get();
    return { t: 'atom', v: text, s: start, e: i, l: sline };
  }

  function readList(open) {
    const start = i, sline = line;
    get();
    const items = [];
    let dot = null;
    for (;;) {
      skip();
      if (i >= n) throw new Error(`EOF in list from line ${sline}`);
      const c = src[i];
      if (c === ')') { get(); return { t: 'list', items, dot, s: start, e: i, l: sline, open }; }
      if (c === ']') {
        if (open === '[') { get(); return { t: 'list', items, dot, s: start, e: i, l: sline, open }; }
        return { t: 'list', items, dot, s: start, e: i, l: sline, open, superClosed: true };
      }
      if (c === '.' && i + 1 < n && DELIM.has(src[i + 1])) {
        get();
        skip();
        if (src[i] === ')' || src[i] === ']') { dot = { t: 'circ' }; continue; }
        dot = read();
        continue;
      }
      const x = read();
      items.push(x);
      if (x.t === 'list' && x.superClosed && open !== '[') {
        return { t: 'list', items, dot, s: start, e: i, l: sline, open, superClosed: true };
      }
    }
  }

  function read() {
    skip();
    if (i >= n) return null;
    const c = src[i];
    const start = i, sline = line;
    if (c === '(' || c === '[') return readList(c);
    if (c === "'" || c === '`' || c === '~' || c === ',') {
      get();
      const x = read();
      return { t: 'macro', m: c, x, s: start, e: i, l: sline };
    }
    if (c === '"') return readString();
    if (c === '{') return readExt();
    if (c === ')' || c === ']') throw new Error(`Unexpected ${c} at line ${line}`);
    return readAtom();
  }

  const forms = [];
  for (;;) {
    skip();
    if (i >= n) break;
    const x = read();
    if (!x) break;
    if (x.superClosed && src[i] === ']') { get(); x.e = i; }
    forms.push(x);
  }
  return forms;
}

export function toText(x) {
  if (!x) return '';
  switch (x.t) {
    case 'atom': return x.v;
    case 'str': return '"' + x.v + '"';
    case 'macro': return x.m + toText(x.x);
    case 'circ': return '';
    case 'list': {
      let s = '(' + x.items.map(toText).join(' ');
      if (x.dot) s += ' . ' + toText(x.dot);
      return s + ')';
    }
  }
  return '?';
}
