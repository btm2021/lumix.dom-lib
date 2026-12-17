#!/usr/bin/env node
// lumix.mjs: devkit of lumix.dom-lib for agents outside the Lumix machine. The compiler (Python dom2pdp, run in Pyodide) and the
// runtime (dp.wasm: the card's dp + script VM) are the very files the Studio uses, pinned in devkit/LOCK.json (devkit/sync.mjs).
//   node devkit/lumix.mjs compile <scene.dom> [--out x.pdp]                 compile; refusals printed with their line
//   node devkit/lumix.mjs check <kind/name> [--publisher id]                 tools/review.py's rules (tools/rules.json) but the native ones
//   node devkit/lumix.mjs preview <scene.dom> [--at 0,1000,..] [--out dir|file.png]   LED pictures 768x256 (x4, as MCP lumix_preview)
//   node devkit/lumix.mjs new <kind>/<name>                                 package skeleton + its test scene
//   node devkit/lumix.mjs submit <kind>/<name> --publisher <id> [--dry-run]   check, then push branch submit/<id>/<kind>-<name>-<version>
// Needs node >= 20 and "npm i" in devkit/ (pyodide 0.29.5); the first run downloads Pillow from the Pyodide CDN.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import zlib from 'node:zlib';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { checkKit } from './sync.mjs';

const KIT = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.dirname(KIT);                          // the lumix.dom-lib checkout
const PKG = path.join(ROOT, 'packages');
const SCENES = path.join(PKG, 'TESTS', 'scenes');
const STEP = 16;                                         // frame step (ms), as dpv_play and packages/TESTS/run.py
const NAME = /^[a-z0-9][a-z0-9-]*\/[a-z0-9][a-z0-9-]*$/;  // <kind>/<name>, as tools/registry.py
const HOST = '/host';
const RULES = JSON.parse(fs.readFileSync(path.join(ROOT, 'tools', 'rules.json'), 'utf8'));  // shared with tools/review.py
const SEMVER = new RegExp(RULES.semver);
const vkey = (v) => { const m = SEMVER.exec(v); return [+m[1], +m[2], +m[3], m[4] == null ? 1 : 0, m[4] || '']; };
const vcmp = (a, b) => { const x = vkey(a), y = vkey(b); for (let i = 0; i < 5; i++) if (x[i] !== y[i]) return x[i] < y[i] ? -1 : 1; return 0; };                                    // the host file system inside Pyodide (NODEFS)

const GLUE = `
import contextlib, io, os, sys, traceback
def dev_run(main, argv, env):
    os.environ.update(env)
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        try:
            rc = main(list(argv))
        except SystemExit as e:
            rc = e.code if isinstance(e.code, int) else 1
        except Exception:
            traceback.print_exc()
            rc = 1
    return [rc or 0, out.getvalue(), err.getvalue()]
def dev_lumix_json(root, path, kind, name):
    if root + '/tools' not in sys.path:
        sys.path.insert(0, root + '/tools')
    import review
    return review.lumix_json(path, kind, name)
def dev_scan(root):
    if root + '/tools' not in sys.path:
        sys.path.insert(0, root + '/tools')
    import registry
    return registry.scan(root)
`;

// ---- compiler (Pyodide) ---------------------------------------------------------------------------------------------
let _py;
async function py() {
  if (_py) return _py;
  const { loadPyodide } = await import('pyodide');
  const { createCompiler } = await import('./dp/v2/web/compiler.js');
  const { default: createV1Font } = await import('./dp/v2/web/v1font.js');
  const indexURL = path.dirname(createRequire(import.meta.url).resolve('pyodide/package.json')) + '/';
  {
    const quiet = async (o) => {                         // no "Loading Pillow" lines
      const p = await loadPyodide(o), lp = p.loadPackage.bind(p);
      p.loadPackage = (n, x) => lp(n, { messageCallback: () => {}, ...x });
      return p;
    };
    const C = await createCompiler({ loadPyodide: quiet, indexURL, createV1Font,
      readBytes: async (p) => new Uint8Array(fs.readFileSync(path.join(KIT, 'dp', p))) });
    _py = C.py;
  }
  _py.FS.mkdirTree(HOST);
  _py.FS.mount(_py.FS.filesystems.NODEFS, { root: '/' }, HOST);
  _py.runPython(GLUE);
  return _py;
}
const unhost = (s) => s.split(HOST + '/').join('/');

/** dom2pdp.py <scene> -o <base> --embed, the CLI of packages/TESTS/run.py, against this repo's packages/. */
async function compile(scene) {
  const P = await py();
  P.FS.mkdirTree('/work/out');
  for (const x of ['.pdp', '.dpv', '.json']) if (P.FS.analyzePath('/work/out/s' + x).exists) P.FS.unlink('/work/out/s' + x);
  const main = P.pyimport('dom2pdp').main;
  const r = P.globals.get('dev_run')(main, ['dom2pdp.py', HOST + path.resolve(scene), '-o', '/work/out/s', '--embed',
    '--build', '/work/build'], P.toPy({ LUMIX_PACKAGES: HOST + PKG })).toJs();
  const read = (p) => (P.FS.analyzePath(p).exists ? Buffer.from(P.FS.readFile(p)) : null);
  const pdp = r[0] === 0 ? read('/work/out/s.pdp') : null;
  return { ok: !!pdp, pdp, dpv: pdp && read('/work/out/s.dpv'), text: unhost((r[1] + r[2]).trim()) };
}

// ---- runtime (dp.wasm) ----------------------------------------------------------------------------------------------
let _dp;
async function dp() {
  if (!_dp) _dp = await (await import('./dp/v2/web/dp.js')).default();
  return _dp;
}
/** dpv_play run mode: frames every 16 ms from 0; at each mark (ms) the first frame with t >= mark gives its hash
 *  (and its RGBA with grab). demo: the live inputs of dp_play.c for a scene without a script (as MCP lumix_preview). */
async function play(pdp, dpv, frames, marks, { demo = 0, grab = false } = {}) {
  const D = await dp();
  const copyIn = (b) => { const p = D._w_alloc(b.length); D.HEAPU8.set(b, p); return p; };
  const e = D._w_open(copyIn(pdp), pdp.length, dpv ? copyIn(dpv) : 0, dpv ? dpv.length : 0);
  if (e) return { status: 'refused step=' + e + ' detail=' + D._w_detail() };
  const info = new Uint32Array(D.HEAPU8.buffer, D._w_info(), 16);
  const w = info[0], h = info[1];
  let sum = 2166136261, steps = 0;
  const todo = [...marks].sort((a, b) => a - b), shots = [];
  for (let k = 0, t = 0; k < frames; k++, t += STEP) {
    D._w_render(t, demo);
    const hh = D._w_hash() >>> 0;
    sum = Math.imul(sum ^ hh, 16777619) >>> 0;
    if (D._w_vm_steps) steps = Math.max(steps, D._w_vm_steps());  // only if a later dp.wasm exports it
    while (todo.length && todo[0] <= t) {
      todo.shift();
      const p = grab ? D._w_rgba() : 0;
      shots.push({ t, hash: hh.toString(16).padStart(8, '0'), rgba: grab ? Buffer.from(D.HEAPU8.subarray(p, p + w * h * 4)) : null });
    }
  }
  const st = D._w_vm_status();
  return { status: st ? 'script_stopped script=' + (st & 255) + ' code=' + (st >> 8) : 'ok', w, h, shots,
    sum: sum.toString(16).padStart(8, '0'), cut: D._w_has_vm() ? D._w_vm_cutoffs() : 0, steps: D._w_vm_steps ? steps : null };
}

// ---- PNG: x4 LED look of v2/mcp/lumix_mcp.py led()/png() (3x3 dot, dim corners, 1 px black gap) ---------------------
function ledPng(w, h, rgba) {
  const rows = [];
  for (let y = 0; y < h; y++) {
    const e = Buffer.alloc(1 + w * 12), m = Buffer.alloc(1 + w * 12);
    for (let x = 0; x < w; x++) {
      const i = (y * w + x) * 4, o = 1 + x * 12;
      for (let c = 0; c < 3; c++) {
        const v = rgba[i + c];
        e[o + c] = v >> 1; e[o + 3 + c] = v; e[o + 6 + c] = v >> 1;
        m[o + c] = v; m[o + 3 + c] = v; m[o + 6 + c] = v;
      }
    }
    rows.push(e, m, e, Buffer.alloc(1 + w * 12));
  }
  const chunk = (t, b) => {
    const tb = Buffer.concat([Buffer.from(t), b]), n = Buffer.alloc(4), c = Buffer.alloc(4);
    n.writeUInt32BE(b.length); c.writeUInt32BE(zlib.crc32(tb) >>> 0);
    return Buffer.concat([n, tb, c]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w * 4, 0); ihdr.writeUInt32BE(h * 4, 4); ihdr[8] = 8; ihdr[9] = 2;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(Buffer.concat(rows), { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}
const pngSize = (f) => { const b = fs.readFileSync(f); return b.toString('latin1', 12, 16) === 'IHDR' ? [b.readUInt32BE(16), b.readUInt32BE(20)] : null; };

// ---- commands -------------------------------------------------------------------------------------------------------
const args = process.argv.slice(2);
const opt = (k) => { const i = args.indexOf(k); return i > 0 ? args[i + 1] : null; };
const die = (m) => { console.error(m); process.exit(2); };

async function cmdCompile(scene) {
  if (!scene || !fs.existsSync(scene)) die('compile: no scene ' + (scene ?? ''));
  const c = await compile(scene);
  if (c.text) console.log(c.text);
  if (!c.ok) { console.log('REFUSED'); return 1; }
  const out = opt('--out');
  if (out) {
    const base = out.replace(/\.pdp$/, '');
    fs.writeFileSync(base + '.pdp', c.pdp);
    if (c.dpv) fs.writeFileSync(base + '.dpv', c.dpv);
    console.log('wrote ' + base + '.pdp' + (c.dpv ? ' + ' + base + '.dpv' : ''));
  }
  return 0;
}

async function cmdPreview(scene) {
  if (!scene || !fs.existsSync(scene)) die('preview: no scene ' + (scene ?? ''));
  const at = (opt('--at') ?? '0,1000,2000,4000').split(',').map(Number);
  if (at.some((t) => !(t >= 0))) die('preview: --at t,t,... in ms');
  const out = opt('--out') ?? '.';
  const single = out.endsWith('.png');
  if (single && at.length !== 1) die('preview: --out file.png takes one --at');
  const c = await compile(scene);
  if (!c.ok) { console.log(c.text + '\nREFUSED'); return 1; }
  const r = await play(c.pdp, c.dpv, Math.floor(Math.max(...at) / STEP) + 2, at, { demo: 1, grab: true });
  if (!r.shots) { console.log(r.status); return 1; }
  for (const s of r.shots) {
    const f = single ? out : path.join(out, 'f_' + String(s.t).padStart(5, '0') + '.png');
    fs.mkdirSync(path.dirname(f), { recursive: true });
    fs.writeFileSync(f, ledPng(r.w, r.h, s.rgba));
    console.log(f + '  t=' + s.t + ' ' + r.w * 4 + 'x' + r.h * 4);
  }
  if (r.status !== 'ok') console.log('note: ' + r.status);
  return 0;
}

function pkgName(a) {
  const n = (a ?? '').replace(/\/+$/, '').replace(/^(\.\/)?packages\//, '');
  if (!NAME.test(n)) die('need <kind>/<name> (or packages/<kind>/<name>), got ' + (a ?? ''));
  return n;
}
const sceneOf = (n) => path.join(SCENES, n.replace('/', '-') + '.dom');
const git = (...a) => execFileSync('git', ['-C', ROOT, ...a], { stdio: 'pipe' }).toString();
function mainRegistry() {  // registry.json of origin/main (what is released), else the local one
  try { return JSON.parse(git('show', 'origin/main:registry.json')); } catch { /* no remote */ }
  try { return JSON.parse(fs.readFileSync(path.join(ROOT, 'registry.json'), 'utf8')); } catch { return { packages: {} }; }
}

/** -> [reasons]; empty = PASS. The rules of tools/review.py (constants in tools/rules.json, lumix.json through its own
 *  lumix_json()), on the working tree instead of a branch; the native part (dpv_play steps) is the reviewer's. */
async function check(name, pub = null, frames = RULES.frames) {
  const bad = [], dir = path.join(PKG, name), rel = 'packages/' + name, [kind, short] = name.split('/');
  const { bad: kit } = checkKit();
  if (kit.length) bad.push('devkit/dp differs from devkit/LOCK.json (' + kit.slice(0, 3).join(', ') + '): do not edit the devkit');
  if (!RULES.kinds.includes(kind)) bad.push("kind '" + kind + "': submissions are " + RULES.kinds.join(', ') + " (lumix/ is Lumix's own)");
  if (!fs.existsSync(dir)) return [...bad, rel + ': no such package'];
  // scope: plain files, allowed names, no sub-directory, sizes
  const scene = sceneOf(name), srel = path.relative(ROOT, scene);
  const plain = (p, r) => {
    const st = fs.lstatSync(p);
    if (st.isSymbolicLink() || !st.isFile()) return bad.push(r + ': plain files only (no link, no sub-directory)'), false;
    if (st.mode & 0o111) bad.push(r + ': exec bit set (chmod -x)');
    const max = r.endsWith('/preview.png') ? RULES.preview_max : RULES.file_max;
    if (st.size > max) bad.push(r + ': ' + st.size + ' B, over ' + max);
    return true;
  };
  for (const f of fs.readdirSync(dir).filter((f) => f !== '.DS_Store')) {
    if (plain(path.join(dir, f), rel + '/' + f) && !RULES.package_files.includes(f) && !RULES.package_exts.some((x) => f.endsWith(x)))
      bad.push(rel + '/' + f + ': only ' + RULES.package_files.join(', ') + ', *' + RULES.package_exts.join(', *'));
  }
  for (const f of RULES.required_files) if (!fs.existsSync(path.join(dir, f))) bad.push(rel + '/' + f + ': missing');
  // lumix.json: review.py lumix_json() itself
  const P = await py();
  const [meta, errs] = P.globals.get('dev_lumix_json')(HOST + ROOT, HOST + path.join(dir, 'lumix.json'), kind, short)
    .toJs({ dict_converter: Object.fromEntries });
  bad.push(...errs.map(unhost));
  const ver = meta?.version;
  // version and owner against origin/main
  const reg = mainRegistry().packages?.[name];
  let state = 'new package';
  if (reg && typeof ver === 'string' && SEMVER.test(ver)) {
    const [disk] = P.globals.get('dev_scan')(HOST + ROOT).toJs({ dict_converter: Object.fromEntries });
    const same = reg.versions?.[ver] && reg.versions[ver].sha256 === disk[name]?.versions?.[ver]?.sha256;
    let owner = 'lumix';
    try { owner = (git('log', '-1', '--format=%B', 'origin/main', '--', rel).match(/^Publisher:\s*(\S+)/m) || [, 'lumix'])[1]; } catch { /* no remote */ }
    state = same ? 'released ' + ver + ', unchanged (nothing to submit)' : 'update of ' + reg.latest + ', owner ' + owner;
    if (!same && vcmp(ver, reg.latest) <= 0) bad.push('version ' + ver + ': must be newer than ' + reg.latest + ' (released versions never change)');
    if (!same && pub && owner !== pub) bad.push(name + " belongs to publisher '" + owner + "': pick another name");
  }
  // preview
  const pv = path.join(dir, 'preview.png'), sz = fs.existsSync(pv) ? pngSize(pv) : null;
  if (fs.existsSync(pv) && !sz) bad.push(rel + '/preview.png: not a PNG');
  else if (sz && (sz[0] !== 3 * sz[1] || sz[0] < RULES.preview_min_width))
    bad.push(rel + '/preview.png: ' + sz.join('x') + ', want 3:1 and at least ' + RULES.preview_min_width + ' wide (768x256: node devkit/lumix.mjs preview ' + srel + ' --at 2000 --out ' + rel + '/preview.png)');
  console.log('package ' + name + '@' + ver + ': ' + state + ', preview.png ' + (sz ? sz.join('x') : '-'));
  // test scene: compile, then play twice on the card's runtime
  if (!fs.existsSync(scene)) return [...bad, srel + ': missing (the test scene of the package)'];
  plain(scene, srel);
  const src = fs.readFileSync(scene, 'utf8');
  if (!new RegExp('from\\s+"' + name.replace(/[-/]/g, '\\$&') + '(@[0-9.]+)?"').test(src)) bad.push(srel + ': must import from "' + name + '"');
  const c = await compile(scene);
  if (!c.ok) return [...bad, (c.text.split('\n').filter((l) => l && !l.includes('warning')).pop() ?? 'dom2pdp refused')];
  const mk = src.match(/marks: ([0-9 ]+)/);  // a scene may pick its own three frames, as run.py
  const marks = (mk ? mk[1].trim().split(/\s+/).map(Number) : [100, frames >> 1, frames - 1]).map((m) => m * STEP);
  const a = await play(c.pdp, c.dpv, frames, marks), b = await play(c.pdp, c.dpv, frames, marks);
  const hs = (a.shots ?? []).map((s) => s.hash);
  console.log('compile: .pdp ' + c.pdp.length + ' B' + (c.dpv ? ', .dpv ' + c.dpv.length + ' B' : ', no script'));
  console.log('runtime: ' + frames + ' frames x 16 ms, ' + a.status + ', cutoffs ' + (a.cut ?? '-') + ', steps max ' +
    (a.steps ?? 'n/a') + ' (ceiling ' + RULES.steps_max + (a.steps == null ? ', measured by the reviewer natively' : '') + '), hashes ' + hs.join('/') + ', sum ' + (a.sum ?? '-'));
  if (a.status !== 'ok') bad.push('runtime: ' + a.status);
  if (a.cut) bad.push('runtime: ' + a.cut + ' budget cutoffs (want 0)');
  if (a.steps != null && a.steps > RULES.steps_max) bad.push('runtime: ' + a.steps + ' VM steps in a frame, over ' + RULES.steps_max);
  if (!hs.length || a.sum !== b.sum || hs.join() !== (b.shots ?? []).map((s) => s.hash).join()) bad.push('runtime: the two runs differ (not deterministic)');
  if (hs.length > 1 && new Set(hs).size < hs.length) console.log('warning: the marked frames are not all different (still picture?)');
  return bad;
}

async function cmdCheck(a) {
  const name = pkgName(a);
  const bad = await check(name, opt('--publisher'));
  for (const r of bad) console.log('  - ' + r);
  console.log((bad.length ? 'FAIL ' : 'PASS ') + name);
  return bad.length ? 1 : 0;
}

function cmdNew(a) {
  const name = pkgName(a), [kind, short] = name.split('/'), dir = path.join(PKG, name), scene = sceneOf(name);
  if (fs.existsSync(dir) || fs.existsSync(scene)) die(name + ' exists');
  fs.mkdirSync(dir, { recursive: true });
  fs.writeFileSync(path.join(dir, 'lumix.json'), JSON.stringify({ name, version: '0.1.0', lang: '2.0',
    description: 'TODO: one line, what it draws', script: 'index.djs', native: [], params: [] }, null, 2) + '\n');
  fs.writeFileSync(path.join(dir, 'index.djs'), '// ' + name + ' 0.1.0: TODO what it draws.\n' +
    '// Contract: setup(w, h) once from init(), step(dt) from update(), paint() from draw().\n\n' +
    'let W = 192;\nlet H = 64;\nlet x = 0;          // 1/256 px\n\n' +
    '/** w, h: canvas size (cv.w, cv.h). */\nexport function setup(w: int, h: int) {\n  W = max(1, w);\n  H = max(1, h);\n  x = 0;\n}\n\n' +
    '/** Moves by dt (ms, clamped to 100). */\nexport function step(dt: time) {\n  x += clamp(int(dt), 0, 100) * 8;\n  if (x >= W << 8) { x -= W << 8; }\n}\n\n' +
    '/** Draws one 4x4 dot crossing the canvas. */\nexport function paint() {\n  clear(#000000);\n  fill(x >> 8, H / 2 - 2, 4, 4, #ffb000);\n}\n');
  fs.writeFileSync(path.join(dir, 'README.md'), '# ' + name + ' 0.1.0\n\nTODO: mô tả (tiếng Việt).\n\n## API\n\n- `setup(w: int, h: int)`\n- `step(dt: time)`\n- `paint()`\n\n' +
    '## Ví dụ\n\n```\n<div rect="0,0,192,64"><canvas id="cv"></canvas></div>\n<script for="cv">\nimport { setup, step, paint } from "' + name + '";\n' +
    'function init() { setup(cv.w, cv.h); }\nfunction update(dt: time) { step(dt); }\nfunction draw() { paint(); }\n</script>\n```\n\n' +
    'Cảnh thử: `packages/TESTS/scenes/' + kind + '-' + short + '.dom`.\n');
  fs.writeFileSync(scene, '<!-- dom 2.0 -->\n<!-- Test of ' + name + ' at its defaults on a full 192x64 canvas. -->\n<description>\n' +
    'template: {id: test-' + kind + '-' + short + ', version: 1.0.0, lang: "2.0", target: led}\nframes: [K3]\nlicense: "Lumix, test"\n</description>\n' +
    '<scene size="192x64">\n<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>\n</scene>\n<script for="cv" seed="7" budget="8000">\n' +
    'import { setup, step, paint } from "' + name + '";\nfunction init() { setup(cv.w, cv.h); }\nfunction update(dt: time) { step(dt); }\nfunction draw() { paint(); }\n</script>\n');
  const r = (p) => path.relative(process.cwd(), p);
  console.log('created ' + r(dir) + '/{lumix.json,index.djs,README.md} and ' + r(scene) + '\nnext:\n' +
    '  node devkit/lumix.mjs preview ' + r(scene) + ' --at 0,1000,2000,4000 --out /tmp/' + kind + '-' + short + '\n' +
    '  node devkit/lumix.mjs preview ' + r(scene) + ' --at 2000 --out ' + r(dir) + '/preview.png\n' +
    '  node devkit/lumix.mjs check ' + name + '\n  node devkit/lumix.mjs submit ' + name + ' --publisher <id>');
  return 0;
}

async function cmdSubmit(a) {
  const name = pkgName(a), pub = opt('--publisher'), dry = args.includes('--dry-run');
  if (!new RegExp('^' + RULES.publisher + '$').test(pub ?? '')) die('submit: --publisher <id> (' + RULES.publisher + ')');
  git('fetch', '-q', 'origin', 'main');
  const bad = await check(name, pub);
  if (bad.length) { for (const r of bad) console.log('  - ' + r); console.log('FAIL ' + name + ': not submitted'); return 1; }
  const ver = JSON.parse(fs.readFileSync(path.join(PKG, name, 'lumix.json'), 'utf8')).version;
  const branch = 'submit/' + pub + '/' + name.replace('/', '-') + '-' + ver;
  const own = ['packages/' + name, 'packages/TESTS/scenes/' + name.replace('/', '-') + '.dom'];
  const wt = fs.mkdtempSync(path.join(os.tmpdir(), 'lumix-submit-'));
  try {
    git('worktree', 'add', '-q', '--detach', wt, 'origin/main');  // the branch = origin/main + this package only
    const G = (...a) => execFileSync('git', ['-C', wt, ...a], { stdio: 'pipe' }).toString();
    fs.rmSync(path.join(wt, own[0]), { recursive: true, force: true });
    fs.cpSync(path.join(ROOT, own[0]), path.join(wt, own[0]), { recursive: true, filter: (s) => !/(__pycache__|\.DS_Store|\.pyc)$/.test(s) });
    fs.copyFileSync(path.join(ROOT, own[1]), path.join(wt, own[1]));
    G('add', '-A', '--', ...own);
    const files = G('diff', '--cached', '--name-only').trim().split('\n').filter(Boolean);
    if (!files.length) { console.log('nothing differs from origin/main: not submitted'); return 1; }
    const foreign = files.filter((f) => !own.some((o) => f === o || f.startsWith(o + '/')));
    if (foreign.length) throw new Error('foreign files: ' + foreign.join(', '));
    G('commit', '-q', '-m', 'submit ' + name + '@' + ver + ' (publisher ' + pub + ')');
    console.log(branch + ' (on origin/main ' + G('rev-parse', '--short', 'HEAD~1').trim() + '):\n' + files.map((f) => '  ' + f).join('\n'));
    if (dry) { console.log('--dry-run: not pushed'); return 0; }
    G('push', '-q', '--force', 'origin', 'HEAD:refs/heads/' + branch);
    console.log('pushed ' + branch + '; verdict later in reviews/log.jsonl on main');
    return 0;
  } finally {
    try { git('worktree', 'remove', '--force', wt); } catch { fs.rmSync(wt, { recursive: true, force: true }); }
  }
}

const cmds = { compile: cmdCompile, check: cmdCheck, preview: cmdPreview, new: cmdNew, submit: cmdSubmit };
if (!cmds[args[0]]) die(fs.readFileSync(fileURLToPath(import.meta.url), 'utf8').split('\n').slice(1, 9).map((l) => l.slice(3)).join('\n'));
process.exit(await cmds[args[0]](args[1]));
