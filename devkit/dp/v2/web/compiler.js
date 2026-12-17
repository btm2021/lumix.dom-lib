// compiler.js: compiler v4 in the browser (and in node for selftest.mjs). Runs the repo's own Python, unchanged, in Pyodide:
// v2/compiler/dom2pdp.py, the one compiler (ADR-0141 section 2): .pdp, and .dpv when the scene has a script (its script
// backend v2/tools/dpvm.py). Pictures stay inside the .pdp (--embed) until the page has an ext io for LMA1 files.
// The one thing Pyodide cannot do is run a C program: fonts.py builds and runs v1font (v2/compiler/v1font.c + the v1
// font tables) with subprocess. Here v1font is the same C built to WebAssembly (v1font.js, make -C v2 web) and
// fonts.subprocess.run calls it; same arguments, same output text, so the same bytes.
export const PYODIDE_URL = 'https://cdn.jsdelivr.net/npm/pyodide@0.29.5/';

// sample scenes (repo paths). Score scenes: their picture assets; games: the sheets of v2/web/sheets.
const SCORE_ASSETS = ['asset:agent-a.bin', 'asset:agent.bin', 'noi-that.bin', 'villa.bin'];
const score = (s, dom) => ({ name: 'score/' + s, dom: 'v2/score/scenes/' + s + '/' + dom,
    assets: { dir: 'v2/score/scenes/' + s + '/assets', names: SCORE_ASSETS } });
export const SAMPLES = [
    score('bds', 'bds-ven-song.dom'), score('data', 'data.dom'), score('fx10', 'fx10.dom'), score('long', 'long.dom'),
    { name: 'game/khai-bao', dom: 'v2/test/games/khai-bao.dom' },
    { name: 'game/bang-tin', dom: 'dom/samples/games/bang-tin.dom' },
    { name: 'game/dom-dom', dom: 'dom/samples/games/dom-dom.dom' },
    { name: 'game/gach', dom: 'dom/samples/games/gach.dom' },
];

const GLUE = `
import json, os, sys, traceback, types
sys.dont_write_bytecode = True
os.environ['LUMIX_PACKAGES'] = '/repo/v2/web/packages'  # lumix.dom-lib, staged by make -C v2 web-packages
for p in ('/repo/dom', '/repo/v2/tools', '/repo/v2/compiler'):
    sys.path.insert(0, p)
from webglue import v1font as _v1
import fonts

class _Done:
    def __init__(self, rc, out, err):
        self.returncode, self.stdout, self.stderr = rc, out, err

def _run(cmd, capture_output=True, text=True, check=False):
    rc, out, err = _v1([str(a) for a in cmd[1:]]).to_py()
    if check and rc:
        raise fonts.FontError('v1font %s: %s' % (' '.join(map(str, cmd[1:])), err))
    return _Done(rc, out, err)

fonts.subprocess = types.SimpleNamespace(run=_run)
fonts.tool = lambda build_dir: 'v1font'
import dom2pdp

def web_compile(dom, assets, sheets_dir):
    res = dict(errors=[], warnings=[], tool='dom2pdp', report=None)
    sheets = {f[:-4]: open(os.path.join(sheets_dir, f), 'rb').read()
              for f in sorted(os.listdir(sheets_dir)) if f.endswith('.bin')}
    for f in ('/work/out.pdp', '/work/out.dpv'):
        if os.path.exists(f):
            os.remove(f)
    try:  # = dom2pdp.py scene.dom /work/out.pdp --assets DIR --embed --sheet NAME=file ...
        rep = dom2pdp.Compiler(dom, '/work/out.pdp', assets, None, None, '/work/build', embed=True, sheets=sheets).run()
        res.update(report=rep, warnings=rep.get('warnings', []), tool='dom2pdp + dpvm' if rep.get('vm') else 'dom2pdp')
    except dom2pdp.CompileError as ex:
        res['errors'].append('dom2pdp: %s' % ex)
    except Exception:
        res['errors'].append('dom2pdp (Python exception):\\n' + traceback.format_exc())
    return json.dumps(res, ensure_ascii=False, default=str)
`;

// readBytes(path from the repo root) -> Uint8Array. log(text): progress.
export async function createCompiler({ loadPyodide, indexURL = PYODIDE_URL, readBytes, createV1Font, log = () => {} }) {
    const [py, v1, list] = await Promise.all([
        loadPyodide({ indexURL }),
        createV1Font({ print: (s) => v1out.push(s), printErr: (s) => v1err.push(s) }),
        readBytes('v2/web/files.json').then((b) => JSON.parse(new TextDecoder().decode(b))),
    ]);
    // @font-face: fonts.TtfFont renders TTF/OTF with Pillow (FreeType); without it such a scene is refused with a line
    await py.loadPackage('pillow').catch((e) => log('pillow: ' + e));
    var v1out = [], v1err = [];
    const v1font = (args) => {
        v1out = []; v1err = [];
        let rc;
        try { rc = v1.callMain(args.toJs ? args.toJs() : args); } catch (e) { rc = e.status ?? 1; }
        return [rc | 0, v1out.join('\n') + '\n', v1err.join('\n')];
    };
    const FS = py.FS;
    const put = (path, bytes) => { FS.mkdirTree(path.slice(0, path.lastIndexOf('/'))); FS.writeFile(path, bytes); };
    log('Pyodide ' + py.version + ': nạp ' + list.length + ' file compiler');
    const files = ['v2/web/sheets/bong.bin', 'v2/web/sheets/o4.bin', ...list];
    const data = await Promise.all(files.map(readBytes));
    files.forEach((f, i) => put(f.startsWith('v2/web/sheets/') ? '/work/sheets/' + f.split('/').pop() : '/repo/' + f, data[i]));
    FS.mkdirTree('/work/assets');
    py.registerJsModule('webglue', { v1font });
    py.runPython(GLUE);
    const webCompile = py.globals.get('web_compile');
    const read = (p) => (py.FS.analyzePath(p).exists ? py.FS.readFile(p) : null);
    return {
        py,
        // dom: source text; domPath: where it sits (repo path of a sample: its relative references resolve as on the
        // CLI), assets: {dir: repo path, files: {name: Uint8Array}} for dom2pdp --assets
        compile({ dom, domPath = 'work/scene.dom', assets = null }) {
            const p = '/' + (domPath.startsWith('work/') ? domPath : 'repo/' + domPath);
            put(p, new TextEncoder().encode(dom));
            let adir = '/work/assets';
            if (assets) {
                adir = '/repo/' + assets.dir;
                for (const [n, b] of Object.entries(assets.files)) put(adir + '/' + n, b);
            }
            const t0 = performance.now();
            const res = JSON.parse(webCompile(p, adir, '/work/sheets'));
            res.ms = performance.now() - t0;
            res.pdp = read('/work/out.pdp');
            res.dpv = read('/work/out.dpv');
            return res;
        },
    };
}
