// sync.mjs: copies the card's compiler + runtime that the Studio uses into devkit/dp/ (same repo-relative paths as
// lumix.compiler-runtime, which compiler.js reads them by) and pins them in devkit/LOCK.json. Run by the lead, never by hand edits.
//   node devkit/sync.mjs [--studio <lumix.vn-studio>]        from Studio public/dp (default; must match its own LOCK.json)
//   node devkit/sync.mjs --cr <lumix.compiler-runtime>       from CR (make -C <CR>/v2 web first), rev = CR git HEAD
//   node devkit/sync.mjs --check                             devkit/dp == devkit/LOCK.json (exit 1 on a difference)
// Not copied: v2/web/packages/** (the devkit compiles against this repo's own packages/). files.json is written without them.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KIT = path.dirname(fileURLToPath(import.meta.url));
const DEST = path.join(KIT, 'dp');
const LOCK = path.join(KIT, 'LOCK.json');
const arg = (k) => { const i = process.argv.indexOf(k); return i > 0 ? process.argv[i + 1] : null; };
const sha = (b) => createHash('sha256').update(b).digest('hex');
const isPkg = (f) => f.startsWith('v2/web/packages/');
const walk = (d, pre = '') => fs.readdirSync(d, { withFileTypes: true }).flatMap((e) =>
  e.isDirectory() ? walk(path.join(d, e.name), pre + e.name + '/') : [pre + e.name]);

export function checkKit() {
  const lock = JSON.parse(fs.readFileSync(LOCK, 'utf8'));
  const have = fs.existsSync(DEST) ? walk(DEST).sort() : [];
  const want = Object.keys(lock.files).sort();
  const bad = [...want.filter((f) => !have.includes(f)).map((f) => 'missing ' + f),
    ...have.filter((f) => !(f in lock.files)).map((f) => 'extra ' + f),
    ...want.filter((f) => have.includes(f) && sha(fs.readFileSync(path.join(DEST, f))) !== lock.files[f]).map((f) => 'changed ' + f)];
  return { lock, bad };
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  if (process.argv.includes('--check')) {
    const { lock, bad } = checkKit();
    for (const b of bad) console.log(b);
    console.log(bad.length ? bad.length + ' difference(s) with devkit/LOCK.json' : `devkit/dp == LOCK.json (CR ${lock.compiler_runtime}, ${Object.keys(lock.files).length} files)`);
    process.exit(bad.length ? 1 : 0);
  }
  let src, rev, list, from;
  if (arg('--cr')) {
    src = path.resolve(arg('--cr'));
    from = 'compiler-runtime';
    rev = execFileSync('git', ['-C', src, 'rev-parse', 'HEAD']).toString().trim();
    const sheets = fs.readdirSync(path.join(src, 'v2/web/sheets')).filter((f) => f.endsWith('.bin')).map((f) => 'v2/web/sheets/' + f);
    const web = ['compiler.js', 'dp.js', 'dp.wasm', 'v1font.js', 'v1font.wasm', 'files.json'].map((f) => 'v2/web/' + f);
    list = [...new Set([...web, ...sheets, ...JSON.parse(fs.readFileSync(path.join(src, 'v2/web/files.json'), 'utf8'))])];
  } else {
    const studio = path.resolve(arg('--studio') ?? path.join(KIT, '../../lumix.vn-studio'));
    src = path.join(studio, 'public/dp');
    from = 'studio public/dp';
    const slock = JSON.parse(fs.readFileSync(path.join(src, 'LOCK.json'), 'utf8'));
    const off = Object.entries(slock.files).filter(([f, h]) => sha(fs.readFileSync(path.join(src, f))) !== h).map(([f]) => f);
    if (off.length) throw new Error('Studio public/dp differs from its LOCK.json: ' + off.join(', '));
    rev = slock.compiler_runtime;
    list = Object.keys(slock.files);
  }
  list = list.filter((f) => !isPkg(f)).sort();
  fs.rmSync(DEST, { recursive: true, force: true });
  const files = {};
  for (const f of list) {
    let b = fs.readFileSync(path.join(src, f));
    if (f === 'v2/web/files.json') b = Buffer.from(JSON.stringify(JSON.parse(b).filter((p) => !isPkg(p)), null, 0) + '\n');
    fs.mkdirSync(path.dirname(path.join(DEST, f)), { recursive: true });
    fs.writeFileSync(path.join(DEST, f), b);
    files[f] = sha(b);
  }
  fs.writeFileSync(LOCK, JSON.stringify({ compiler_runtime: rev, from, files }, null, 1) + '\n');
  console.log(`devkit/dp: ${list.length} files from ${src} (CR ${rev})`);
}
