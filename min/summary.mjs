import fs from 'node:fs';

const runs = new Map();
let key;
const add = (metric, ms) => {
   const k = `${key} ${metric}`;
   runs.set(k, [...(runs.get(k) ?? []), ms]);
};

for (const line of fs.readFileSync(0, 'utf8').split('\n').map(l => l.trim())) {
   let m;
   if ((m = line.match(/^(minlib|so|min) (empty|sotest)$/))) key = m.slice(1).join(' ');
   else if ((m = line.match(/^wall ([\d.]+) ms$/))) add('wall', +m[1]);
   else if ((m = line.match(/^picolisp ([\d.]+) ms, checks ([\d.]+) ms$/))) {
      add('picolisp', +m[1]);
      add('checks', +m[2]);
   }
}

console.log('library host metric: runs, min, median, max (ms)');
for (const [k, ms] of runs) {
   const s = [...ms].sort((a, b) => a - b);
   console.log(`${k}: ${s.length}, ${s[0]}, ${s[s.length >> 1]}, ${s[s.length - 1]}`);
}
