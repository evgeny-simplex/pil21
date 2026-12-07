export function splitCSource(src) {
  const lines = src.split('\n');
  if (lines[lines.length - 1] === '') lines.pop();
  const items = [];
  let k = 0;
  let inBlockComment = false;
  while (k < lines.length) {
    const ln = lines[k];
    const t = ln.trim();
    if (t === '') { k++; continue; }
    if (inBlockComment || t.startsWith('/*')) {
      const start = k;
      while (k < lines.length && !lines[k].includes('*/')) k++;
      inBlockComment = false;
      items.push({ kind: 'comment', name: '', startLine: start + 1, endLine: k + 1, text: lines.slice(start, k + 1).join('\n') });
      k++;
      continue;
    }
    if (t.startsWith('//')) {
      items.push({ kind: 'comment', name: t, startLine: k + 1, endLine: k + 1, text: ln });
      k++;
      continue;
    }
    if (/^#\s*if/.test(t)) {
      const start = k;
      let depth = 0;
      for (; k < lines.length; k++) {
        const s = lines[k].trim();
        if (/^#\s*if/.test(s)) depth++;
        else if (/^#\s*endif/.test(s) && --depth === 0) break;
      }
      items.push({ kind: 'cond', name: t, startLine: start + 1, endLine: k + 1, text: lines.slice(start, k + 1).join('\n') });
      k++;
      continue;
    }
    if (t.startsWith('#')) {
      let m;
      let kind = 'pp', name = t;
      if ((m = t.match(/^#\s*include\s+(\S+)/))) { kind = 'include'; name = m[1]; }
      else if ((m = t.match(/^#\s*define\s+([A-Za-z_]\w*)/))) { kind = 'define'; name = m[1]; }
      else if ((m = t.match(/^#\s*(\w+)/))) { kind = 'pp'; name = t; }
      const start = k;
      while (lines[k].endsWith('\\') && k + 1 < lines.length) k++;
      items.push({ kind, name, startLine: start + 1, endLine: k + 1, text: lines.slice(start, k + 1).join('\n') });
      k++;
      continue;
    }
    const start = k;
    let depth = 0, done = false, sawBrace = false;
    let text = '';
    for (; k < lines.length && !done; k++) {
      const l = lines[k];
      text += l + '\n';
      let inStr = false, inChr = false;
      for (let c = 0; c < l.length; c++) {
        const ch = l[c];
        if (inStr) { if (ch === '\\') c++; else if (ch === '"') inStr = false; continue; }
        if (inChr) { if (ch === '\\') c++; else if (ch === "'") inChr = false; continue; }
        if (ch === '/' && l[c + 1] === '/') break;
        if (ch === '"') { inStr = true; continue; }
        if (ch === "'") { inChr = true; continue; }
        if (ch === '{') { depth++; sawBrace = true; }
        else if (ch === '}') { depth--; if (depth === 0) {
          const restL = l.slice(c + 1).trim();
          if (restL === '' || restL.startsWith('//')) { done = !/=\s*$/.test(text.split('{')[0]) || restL === ''; }
          if (restL.startsWith(';')) done = true;
        } }
        else if (ch === ';' && depth === 0) { done = true; break; }
      }
    }
    const head = text.split('{')[0];
    let kind, name;
    const isFun = /\)\s*(__attribute__\s*\(\(.*\)\)\s*)?$/.test(head.trim()) && sawBrace && !/=/.test(head);
    if (isFun) {
      const m = head.match(/([A-Za-z_]\w*)\s*\([^()]*(\([^()]*\)[^()]*)*\)\s*$/);
      kind = 'function'; name = m ? m[1] : head.trim();
    } else if (/^\s*typedef/.test(head)) {
      const m = text.match(/([A-Za-z_]\w*)\s*\)?\s*(\([^)]*\))?\s*;\s*$/m);
      kind = 'typedef'; name = m ? m[1] : text.trim();
    } else if (/\(/.test(head.split('=')[0]) && !sawBrace) {
      const m = head.split('=')[0].match(/([A-Za-z_]\w*)\s*\(/);
      const m2 = head.match(/\(\s*\*\s*([A-Za-z_]\w*)\s*\)/);
      kind = 'prototype'; name = m2 ? m2[1] : (m ? m[1] : head.trim());
    } else {
      const lhs = head.split('=')[0];
      const m = lhs.match(/([A-Za-z_$]\w*)\s*(\[[^\]]*\])*\s*;?\s*$/);
      kind = 'global'; name = m ? m[1] : lhs.trim();
      if (/,/.test(lhs) && !/\(/.test(lhs)) {
        const decl = lhs.replace(/^\s*(const\s+|static\s+|extern\s+)*\w+\s+/, '');
        name = decl.split(',').map((s) => s.replace(/[*;\s]|\[.*\]/g, '')).join(',');
      }
    }
    items.push({ kind, name, startLine: start + 1, endLine: k, text: lines.slice(start, k).join('\n') });
  }
  return { src, lines, items };
}
