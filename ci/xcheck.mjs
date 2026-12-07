import fs from 'node:fs';

const [JSONF, ...SPECS] = process.argv.slice(2);
const report = JSON.parse(fs.readFileSync(JSONF, 'utf8'));

function entered(files) {
  const m = new Map();
  for (const file of files) {
    if (!fs.existsSync(file)) continue;
    let name = null;
    for (const l of fs.readFileSync(file, 'utf8').split('\n')) {
      let x;
      if ((x = l.match(/^  (\S.*):$/))) name = x[1].replace(/^.*;/, '');
      else if (name && (x = l.match(/^    Block counts: \[(.*)\]/))) m.set(name, (m.get(name) || 0) + Number(x[1].split(',')[0]));
    }
  }
  return m;
}

let bad = 0;
for (let k = 0; k < SPECS.length; k += 3) {
  const [label, existing, all] = SPECS.slice(k, k + 3);
  const r = report.find((r) => r.label === label);
  for (const [key, files] of [['existing', existing], ['all', all]]) {
    const pgo = entered(files.split(','));
    const diff = r.rows.filter((row) => (row[key] > 0) !== ((pgo.get(row.f) || 0) > 0)).map((row) => `${row.f}:sancov=${row[key] > 0 ? 1 : 0},pgo=${pgo.get(row.f) || 0}`);
    console.log(`${label} ${key}: ${r.rows.length - diff.length} of ${r.rows.length} agree${diff.length ? '; differ: ' + diff.join(' ') : ''}`);
    bad += diff.length;
  }
}
process.exit(bad ? 1 : 0);
