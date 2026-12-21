#!/usr/bin/env python3
"""review.py: review the package submissions of lumix.dom-lib (runs on the Lumix machine, with lumix.compiler-runtime).

    LUMIX_CR=<lumix.compiler-runtime> python3 -I -B tools/review.py --dry-run [--only BRANCH] [--repo DIR]
    LUMIX_CR=<lumix.compiler-runtime> python3 -I -B tools/review.py [--only BRANCH] [--repo DIR]
    python3 -I -B tools/review.py --reject BRANCH --reason "why" [--reason ...] [--repo DIR]
    LUMIX_CR=... python3 -I -B tools/review.py --selftest

A submission is a branch submit/<publisher>/<kind>-<name>-<version> pushed by an outside agent: one package only, it may
add or change packages/<kind>/<name>/ and packages/TESTS/scenes/<kind>-<name>.dom, and in BACKLOG.md only lines that
name <kind>/<name>. Each branch on origin is judged on a temporary worktree of origin/main (the repo's own checkout is not
touched):
  scope     the files above only; plain files (no link, no submodule, no exec bit); lumix.json, *.djs, *.dcss, README.md,
            preview.png; no sub-directory; a file <= 64 KB, preview.png <= 512 KB
  package   kind in KINDS (lumix/ is Lumix's own); lumix.json: name, semver version, description, lang 2.0, script
            index.djs, native [] or absent, params well formed, needs a list of tools/rules.json "needs" (and the reviewer's
            LUMIX_CR has them); README.md and preview.png present; the branch name matches
            publisher / kind / name / version
  version   newer than the latest in registry.json; a package already there belongs to the publisher of its last commit
            on main (trailer "Publisher:", none = lumix): another publisher is refused
  preview   PNG, width = 3 x height, width >= 192, <= 512 KB
  run       the test scene imports the package; dom2pdp (--embed --map, LUMIX_PACKAGES = the worktree) then dpv_play twice
            (FRAMES frames of 16 ms; the card's dp + script VM): no refusal, no stopped script, 0 budget cutoffs, the two
            runs equal, max VM steps in a frame <= STEPS_MAX
  registry  tools/registry.py --write then --check on the worktree (a released version cannot change)
Verdict PASS (real mode): the package is squashed onto main (author = the branch tip's author; trailers Publisher, Source),
registry.json + catalog.json rewritten, the BACKLOG.md line marked done, a "pass" line added to reviews/log.jsonl, tag
<kind>/<name>@<version>; then one atomic push: main, the tag, deletion of the branch.
Verdict FAIL: a "fail" line {branch, name, version, publisher, verdict, reasons, at, sha} in reviews/log.jsonl on main,
atomic push of main + deletion of the branch. --dry-run prints the verdicts and changes nothing anywhere.
--reject: a fail line with the given reasons (taste, copy of another package...) without running the checks.
"""
import datetime
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "packages", "TESTS"))
import run  # noqa: E402  dom2pdp / dpv_play paths of LUMIX_CR, play()

with open(os.path.join(ROOT, "tools", "rules.json"), encoding="utf-8") as _f:
    RULES = json.load(_f)  # shared with devkit/lumix.mjs check: change the rules there
KINDS = tuple(RULES["kinds"])
STEPS_MAX = RULES["steps_max"]       # max VM steps in one frame of the test scene (the card's default budget per script)
FRAMES = RULES["frames"]             # 16 ms frames per run
FILE_MAX = RULES["file_max"]
PREVIEW_MAX = RULES["preview_max"]
PREVIEW_MIN_W = RULES["preview_min_width"]
EXTS = tuple(RULES["package_exts"])
FIXED = tuple(RULES["package_files"])
REQUIRED = tuple(RULES["required_files"])
BRANCH = re.compile(r"^submit/(%s)/(.+)$" % RULES["publisher"])
SEMVER = re.compile(RULES["semver"])
PTYPES = tuple(RULES["param_types"])
DESC_MIN, DESC_MAX = RULES["description_len"]


def git(repo, *a, check=True):
    p = subprocess.run(["git", "-C", repo] + list(a), capture_output=True, text=True)
    if check and p.returncode:
        raise RuntimeError("git %s: %s" % (" ".join(a), (p.stderr or p.stdout).strip()))
    return p.stdout


def vkey(v):
    m = SEMVER.match(v)
    return (int(m[1]), int(m[2]), int(m[3]), m[4] is None, m[4] or "")


def now():
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def png_size(path):
    with open(path, "rb") as f:
        b = f.read(24)
    if len(b) < 24 or b[:8] != b"\x89PNG\r\n\x1a\n" or b[12:16] != b"IHDR":
        return None
    return struct.unpack(">II", b[16:24])


def owner(repo, ref, path):
    """Publisher of the last commit on ref that touched path (trailer "Publisher: x"); lumix when there is none."""
    msg = git(repo, "log", "-1", "--format=%B", ref, "--", path)
    m = re.search(r"^Publisher:\s*(\S+)", msg, re.M)
    return m.group(1) if m else "lumix"


def check_params(ps):
    errs = []
    if not isinstance(ps, list):
        return ["lumix.json: params must be a list"]
    for i, p in enumerate(ps):
        if not isinstance(p, dict) or not isinstance(p.get("name"), str) or p.get("type") not in PTYPES \
                or "default" not in p or not isinstance(p.get("label"), str):
            errs.append("lumix.json: params[%d] needs name, type (%s), default, label" % (i, "|".join(PTYPES)))
        elif p["type"] in ("int", "enum") and not (isinstance(p.get("min"), int) and isinstance(p.get("max"), int)
                                                   and isinstance(p["default"], int) and p["min"] <= p["default"] <= p["max"]):
            errs.append("lumix.json: params[%d] (%s): min <= default <= max, integers" % (i, p["name"]))
        elif p["type"] == "enum" and len(p.get("options") or []) != p["max"] - p["min"] + 1:
            errs.append("lumix.json: params[%d] (%s): options must name every value min..max" % (i, p["name"]))
    return errs


def scope(repo, mb, tip):
    """-> (kind, name, [reasons]) from the branch's changes since its merge base."""
    out = git(repo, "diff", "--name-status", "--no-renames", "-z", mb, tip)
    f = out.split("\0")
    changes = [(f[i], f[i + 1]) for i in range(0, len(f) - 1, 2)]
    pk = sorted({tuple(p.split("/")[1:3]) for _, p in changes
                 if p.startswith("packages/") and not p.startswith("packages/TESTS/") and len(p.split("/")) >= 4})
    if len(pk) != 1:
        return None, None, ["one package per branch: the branch changes %s" % (", ".join("/".join(x) for x in pk) or "no package")]
    kind, name = pk[0]
    pdir, scene, errs = "packages/%s/%s/" % (kind, name), "packages/TESTS/scenes/%s-%s.dom" % (kind, name), []
    for st, p in changes:
        if p.startswith(pdir):
            rest = p[len(pdir):]
            if "/" in rest:
                errs.append("%s: no sub-directory in a package" % p)
            elif st != "D" and rest not in FIXED and not rest.endswith(EXTS):
                errs.append("%s: only lumix.json, README.md, preview.png, *.djs, *.dcss" % p)
        elif p == "BACKLOG.md":
            diff = git(repo, "diff", "-U0", mb, tip, "--", "BACKLOG.md")
            bad = [ln for ln in diff.splitlines() if ln[:1] in "+-" and not ln.startswith(("+++", "---"))
                   and "%s/%s" % (kind, name) not in ln]
            if bad:
                errs.append("BACKLOG.md: only the line of %s/%s may change (%s)" % (kind, name, bad[0][:80]))
        elif p != scene:
            errs.append("%s: outside the package (allowed: %s, %s, BACKLOG.md line)" % (p, pdir, scene))
    for ln in git(repo, "ls-tree", "-r", "-l", tip, "--", pdir, scene).splitlines():
        meta, path = ln.split("\t", 1)
        mode, _, _, size = meta.split()
        if mode != "100644":
            errs.append("%s: mode %s (plain files only: no link, submodule, exec bit)" % (path, mode))
        elif int(size) > (PREVIEW_MAX if path.endswith("/preview.png") else FILE_MAX):
            errs.append("%s: %s B, over the limit" % (path, size))
    return kind, name, errs


def lumix_json(path, kind, name):
    try:
        with open(path, encoding="utf-8") as f:
            m = json.load(f)
    except (OSError, ValueError) as e:
        return None, ["lumix.json: %s" % e]
    if not isinstance(m, dict):
        return None, ["lumix.json: not an object"]
    errs = []
    if m.get("name") != "%s/%s" % (kind, name):
        errs.append("lumix.json: name must be %s/%s" % (kind, name))
    if not isinstance(m.get("version"), str) or not SEMVER.match(m["version"]):
        errs.append("lumix.json: version must be semver X.Y.Z")
    d = m.get("description")
    if not isinstance(d, str) or not DESC_MIN <= len(d) <= DESC_MAX:
        errs.append("lumix.json: description %d..%d characters" % (DESC_MIN, DESC_MAX))
    if m.get("lang") != RULES["lang"]:
        errs.append('lumix.json: lang must be "%s"' % RULES["lang"])
    if m.get("script") != RULES["script"]:
        errs.append('lumix.json: script must be "%s"' % RULES["script"])
    if m.get("native") not in (None, []):
        errs.append("lumix.json: native must be [] (no native code in a package)")
    if "params" in m:
        errs += check_params(m["params"])
    if not isinstance(m.get("requires", {}), dict):
        errs.append("lumix.json: requires must be {name: version}")
    nd = m.get("needs", [])
    if not isinstance(nd, list) or any(x not in RULES["needs"] for x in nd):
        errs.append("lumix.json: needs must be a list of %s" % ", ".join(sorted(RULES["needs"])))
    return m, errs


def run_scene(wt, scene, work):
    """-> (reasons, warnings, facts) of the test scene on the native compiler and runtime."""
    base = os.path.join(work, "scene")
    env = dict(os.environ, LUMIX_PACKAGES=os.path.join(wt, "packages"))
    env.pop("LUMIX_ROOT", None)
    p = subprocess.run([sys.executable, "-I", "-B", run.DOM2PDP, scene, "-o", base, "--embed", "--map",
                        "--build", os.path.join(work, "fontbuild")], capture_output=True, text=True, env=env)
    if p.returncode or not os.path.isfile(base + ".pdp"):
        msg = run.first_error(p.stdout + p.stderr).replace(wt + os.sep, "")
        return [msg if msg.startswith("dom2pdp") else "dom2pdp: " + msg], [], {}
    warns = [ln.split("warning: ", 1)[-1] for ln in (p.stdout + p.stderr).splitlines() if "warning" in ln]
    with open(scene, encoding="utf-8") as f:
        mk = re.search(r"marks: ([0-9 ]+)", f.read())
    marks = [int(x) for x in mk.group(1).split()] if mk else [100, FRAMES // 2, FRAMES - 1]
    run.build_player()
    r1, r2 = run.play(base, FRAMES, marks), run.play(base, FRAMES, marks)
    reasons = []
    if r1["status"] != "ok":
        reasons.append("dpv_play: " + r1["status"])
    if r1["cut"] != "0":
        reasons.append("dpv_play: %s budget cutoffs (want 0)" % r1["cut"])
    if (r1["hashes"], r1["sum"]) != (r2["hashes"], r2["sum"]) or not r1["hashes"]:
        reasons.append("dpv_play: the two runs differ (not deterministic)")
    steps = int(r1["max"]) if r1["max"].isdigit() else 0
    if steps > STEPS_MAX:
        reasons.append("dpv_play: %d VM steps in a frame, over %d" % (steps, STEPS_MAX))
    if len(set(r1["hashes"])) < len(r1["hashes"]):
        warns.append("frames at marks %s are not all different (still picture?)" % "/".join(map(str, marks)))
    facts = dict(steps_max=steps, pdp_bytes=os.path.getsize(base + ".pdp"),
                 dpv_bytes=os.path.getsize(base + ".dpv") if os.path.isfile(base + ".dpv") else 0)
    return reasons, warns, facts


def judge(repo, wt, branch, base):
    """Applies the branch's package onto wt (checked out at base) and checks it. -> dict(reasons, warnings, ...)."""
    tip = git(repo, "rev-parse", "origin/" + branch).strip()
    r = dict(branch=branch, sha=tip, name=None, version=None, publisher=None, reasons=[], warnings=[], facts={})
    m = BRANCH.match(branch)
    if not m:
        r["reasons"].append("branch name: submit/<publisher>/<kind>-<name>-<version>, publisher [a-z0-9-]{2,32}")
        return r
    r["publisher"] = pub = m.group(1)
    mb = git(repo, "merge-base", base, tip, check=False).strip()
    if not mb:
        r["reasons"].append("the branch has no common history with main: branch it from origin/main")
        return r
    kind, name, errs = scope(repo, mb, tip)
    r["reasons"] += errs
    if not kind:
        return r
    r["name"] = full = "%s/%s" % (kind, name)
    if kind not in KINDS:
        r["reasons"].append("kind '%s': submissions are %s (lumix/ is Lumix's own)" % (kind, ", ".join(KINDS)))
    if r["reasons"]:
        return r
    pdir, scene = "packages/%s" % full, "packages/TESTS/scenes/%s-%s.dom" % (kind, name)
    git(wt, "rm", "-r", "-q", "--ignore-unmatch", "--", pdir)
    have = set(git(repo, "ls-tree", "-r", "--name-only", tip, "--", pdir, scene).split())
    if any(p.startswith(pdir + "/") for p in have):
        git(wt, "checkout", tip, "--", pdir)
    if scene in have:
        git(wt, "checkout", tip, "--", scene)
    else:
        r["reasons"].append("%s: missing (the test scene of the package)" % scene)
    meta, errs = lumix_json(os.path.join(wt, pdir, "lumix.json"), kind, name)
    r["reasons"] += errs
    for f in REQUIRED:
        if not os.path.isfile(os.path.join(wt, pdir, f)):
            r["reasons"].append("%s/%s: missing" % (pdir, f))
    if meta and isinstance(meta.get("version"), str) and SEMVER.match(meta["version"]):
        r["version"] = ver = meta["version"]
        if branch != "submit/%s/%s-%s-%s" % (pub, kind, name, ver):
            r["reasons"].append("branch name must be submit/%s/%s-%s-%s" % (pub, kind, name, ver))
        with open(os.path.join(wt, "registry.json"), encoding="utf-8") as f:
            reg = json.load(f).get("packages", {})
        if full in reg:
            if vkey(ver) <= vkey(reg[full]["latest"]):
                r["reasons"].append("version %s: must be newer than %s (released versions never change)"
                                    % (ver, reg[full]["latest"]))
            own = owner(wt, base, pdir)
            if own != pub:
                r["reasons"].append("%s belongs to publisher '%s': pick another name" % (full, own))
        for dep in (meta.get("requires") or {}):
            if dep not in reg or reg[dep].get("removed"):
                r["reasons"].append("requires %s: not in registry.json" % dep)
        twins = sorted(n for n in reg if n.split("/")[-1] == name and n != full and not reg[n].get("removed"))
        if twins:
            r["warnings"].append("same short name as %s" % ", ".join(twins))
    pv = os.path.join(wt, pdir, "preview.png")
    if os.path.isfile(pv):
        sz = png_size(pv)
        if not sz:
            r["reasons"].append("preview.png: not a PNG")
        elif sz[0] != 3 * sz[1] or sz[0] < PREVIEW_MIN_W:
            r["reasons"].append("preview.png: %dx%d, want 3:1 and at least %d wide (768x256 from the devkit)"
                                % (sz + (PREVIEW_MIN_W,)))
    if scene in have:
        with open(os.path.join(wt, scene), encoding="utf-8") as f:
            if not re.search(r'from\s+"%s(@[0-9.]+)?"' % re.escape(full), f.read()):
                r["reasons"].append('%s: must import from "%s"' % (scene, full))
    if r["reasons"]:
        return r
    miss = sorted(set(meta.get("needs") or []) - run.cr_features())
    if miss:
        r["reasons"].append("needs %s: the reviewer's compiler / runtime does not have it yet, submit again later"
                            % ", ".join(miss))
        return r
    work = tempfile.mkdtemp(prefix="dom-lib-review-")
    try:
        reasons, warns, facts = run_scene(wt, os.path.join(wt, scene), work)
    finally:
        shutil.rmtree(work, ignore_errors=True)
    r["reasons"] += reasons
    r["warnings"] += warns
    r["facts"] = facts
    if not reasons:
        reg_py = os.path.join(wt, "tools", "registry.py")
        for a in ("--write", "--check"):
            p = subprocess.run([sys.executable, "-I", "-B", reg_py, a], capture_output=True, text=True, cwd=wt)
            if p.returncode:
                r["reasons"].append("registry %s: %s" % (a, (p.stdout + p.stderr).strip()[-300:]))
                break
    return r


def append_log(wt, r, verdict):
    os.makedirs(os.path.join(wt, "reviews"), exist_ok=True)
    line = dict(branch=r["branch"], name=r["name"], version=r["version"], publisher=r["publisher"], verdict=verdict,
                reasons=r["reasons"], at=now(), sha=r["sha"])
    with open(os.path.join(wt, "reviews", "log.jsonl"), "a", encoding="utf-8") as f:
        f.write(json.dumps(line, ensure_ascii=False) + "\n")
    git(wt, "add", "reviews/log.jsonl")


def mark_backlog(wt, full, pub, ver):
    """The BACKLOG.md line naming `full` becomes "- [x] ... (xong: pub, ver)"."""
    p = os.path.join(wt, "BACKLOG.md")
    if not os.path.isfile(p):
        return
    with open(p, encoding="utf-8") as f:
        lines = f.read().split("\n")
    for i, ln in enumerate(lines):
        if "`%s`" % full in ln and ln.lstrip().startswith("- ["):
            ln = re.sub(r"\s*\((đang làm|xong):[^)]*\)\s*$", "", re.sub(r"^(\s*)- \[[ ~x]\]", r"\1- [x]", ln))
            lines[i] = ln + " (xong: %s, %s)" % (pub, ver)
    with open(p, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    git(wt, "add", "BACKLOG.md")


def accept(repo, wt, r):
    full, ver, pub = r["name"], r["version"], r["publisher"]
    cat = os.path.join(wt, "tools", "catalog.py")
    if os.path.isfile(cat):
        subprocess.run([sys.executable, "-I", "-B", cat, "--write"], check=True, capture_output=True, cwd=wt)
        git(wt, "add", "catalog.json")
    mark_backlog(wt, full, pub, ver)
    append_log(wt, r, "pass")
    git(wt, "add", "-A", "--", "packages/" + full, "packages/TESTS/scenes", "registry.json")
    author = git(repo, "log", "-1", "--format=%an <%ae>", r["sha"]).strip()
    with open(os.path.join(wt, "packages", full, "lumix.json"), encoding="utf-8") as f:
        desc = json.load(f)["description"]
    msg = "%s %s: %s\n\nPublisher: %s\nAuthor: %s\nSource: %s @ %s\nReviewed-by: tools/review.py\n" % (
        full, ver, desc, pub, author, r["branch"], r["sha"])
    git(wt, "commit", "-q", "--author", author, "-m", msg)
    tag = "%s@%s" % (full, ver)
    git(wt, "tag", tag)
    git(wt, "push", "-q", "--atomic", "origin", "HEAD:refs/heads/main", "refs/tags/" + tag, ":refs/heads/" + r["branch"])


def refuse(wt, r):
    append_log(wt, r, "fail")
    git(wt, "commit", "-q", "-m", "review: reject %s\n\n%s\n" % (r["branch"], "\n".join("- " + x for x in r["reasons"])))
    git(wt, "push", "-q", "--atomic", "origin", "HEAD:refs/heads/main", ":refs/heads/" + r["branch"])


def reset(wt, ref):
    git(wt, "reset", "-q", "--hard", ref)
    git(wt, "clean", "-q", "-fdx")


def manual(repo, branch, reasons):
    """--reject: no checks, name and version read from the branch name."""
    r = dict(branch=branch, sha=git(repo, "rev-parse", "origin/" + branch).strip(), publisher=None, name=None,
             version=None, reasons=list(reasons), warnings=[], facts={})
    m = BRANCH.match(branch)
    mm = re.match(r"^([a-z0-9]+)-(.+)-(\d+\.\d+\.\d+\S*)$", m.group(2)) if m else None
    if m:
        r["publisher"] = m.group(1)
    if mm:
        r.update(name="%s/%s" % (mm.group(1), mm.group(2)), version=mm.group(3))
    return r


def review(repo, dry, only=None, reject=None):
    """-> [(result, verdict)]. reject = (branch, [reasons]) for a manual refusal."""
    git(repo, "fetch", "-q", "--prune", "--tags", "origin")
    branches = [b[len("origin/"):] for b in git(repo, "for-each-ref", "--format=%(refname:short)",
                                                "refs/remotes/origin/submit/").split()]
    want = reject[0] if reject else only
    if want:
        if want not in branches:
            sys.exit("no branch origin/%s" % want)
        branches = [want]
    base = git(repo, "rev-parse", "origin/main").strip()
    wt = tempfile.mkdtemp(prefix="dom-lib-review-wt-")
    git(repo, "worktree", "add", "-q", "--detach", wt, base)
    results = []
    try:
        for b in branches:
            reset(wt, base)
            r = manual(repo, b, reject[1]) if reject else judge(repo, wt, b, base)
            verdict = "fail" if r["reasons"] else "pass"
            results.append((r, verdict))
            print("%s %s  %s@%s  publisher %s  %s" % (verdict.upper(), b, r["name"], r["version"], r["publisher"],
                                                     " ".join("%s=%s" % kv for kv in sorted(r["facts"].items()))))
            for x in r["reasons"]:
                print("  reason:", x)
            for x in r["warnings"]:
                print("  warning:", x)
            if dry:
                continue
            if verdict == "pass":
                accept(repo, wt, r)
            else:
                reset(wt, base)
                refuse(wt, r)
            base = git(wt, "rev-parse", "HEAD").strip()
    finally:
        git(repo, "worktree", "remove", "--force", wt, check=False)  # the temporary worktree made above
        shutil.rmtree(wt, ignore_errors=True)
        git(repo, "worktree", "prune", check=False)
    if not branches:
        print("no submit/* branch on origin")
    if dry:
        print("dry run: nothing changed")
    return results


# ------------------------------------------------------------------ selftest
DOT_DJS = """// fx/dot 0.1.0: one dot crossing the canvas (selftest package).
let W = 192;
let x = 0;
/** w: canvas width. */
export function setup(w: int) { W = max(8, w); }
/** Moves by dt. */
export function step(dt: time) { x = (x + clamp(int(dt), 0, 100) / 4) % W; }
/** Draws the dot. */
export function paint() { clear(#000000); fill(x, 30, 4, 4, #ffcc00); }
"""
DOT_DOM = """<!-- dom 2.0 -->
<description>
template: {id: test-fx-dot, version: 1.0.0, lang: "2.0", target: led}
frames: [K3]
license: "test"
</description>
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/dot";
function init() { setup(cv.w); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
"""


def tiny_png(w, h):
    import zlib

    def chunk(t, b):
        return struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b) & 0xFFFFFFFF)
    raw = b"".join(b"\0" + b"\0" * (w * 3) for _ in range(h))
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + \
        chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")


def selftest():
    def put(root, files):
        for p, t in files.items():
            fp = os.path.join(root, p)
            os.makedirs(os.path.dirname(fp), exist_ok=True)
            with open(fp, "wb") as f:
                f.write(t if isinstance(t, bytes) else t.encode())

    def meta(v, name="fx/dot"):
        return json.dumps(dict(name=name, version=v, lang="2.0", description="A dot crossing the canvas",
                               script="index.djs", native=[]))

    def branch(clone, name, files, who):
        git(clone, "checkout", "-q", "-B", name, "origin/main")
        put(clone, files)
        git(clone, "add", "-A")
        git(clone, "-c", "user.name=" + who, "-c", "user.email=%s@example.com" % who, "commit", "-q", "-m", "submit")
        git(clone, "push", "-q", "origin", name)

    def pkg(v):
        return {"packages/fx/dot/lumix.json": meta(v), "packages/fx/dot/index.djs": DOT_DJS,
                "packages/fx/dot/README.md": "# fx/dot\n", "packages/fx/dot/preview.png": tiny_png(768, 256),
                "packages/TESTS/scenes/fx-dot.dom": DOT_DOM}

    def verdicts(res):
        return {r["branch"]: (verdict, r["reasons"]) for r, verdict in res}

    bl0 = "# Backlog\n\n- [ ] `fx/dot` một chấm chạy ngang\n- [ ] `fx/other` khác\n"
    tmp = tempfile.mkdtemp(prefix="dom-lib-review-selftest-")
    try:
        origin, seed, clone = (os.path.join(tmp, x) for x in ("origin.git", "seed", "clone"))
        subprocess.run(["git", "init", "-q", "--bare", "-b", "main", origin], check=True)
        subprocess.run(["git", "init", "-q", "-b", "main", seed], check=True)
        for k, v in (("user.name", "reviewer"), ("user.email", "r@example.com")):
            git(seed, "config", k, v)
        for f in ("tools/registry.py", "tools/catalog.py"):
            with open(os.path.join(ROOT, f), "rb") as fh:
                put(seed, {f: fh.read()})
        put(seed, {"registry.json": '{\n  "packages": {},\n  "schema": 1\n}\n', "BACKLOG.md": bl0})
        git(seed, "add", "-A")
        git(seed, "commit", "-q", "-m", "seed")
        git(seed, "remote", "add", "origin", origin)
        git(seed, "push", "-q", "origin", "main")
        subprocess.run(["git", "clone", "-q", origin, clone], check=True)
        for k, v in (("user.name", "reviewer"), ("user.email", "r@example.com")):
            git(clone, "config", k, v)
        branch(clone, "submit/alice/fx-dot-0.1.0", dict(pkg("0.1.0"), **{"BACKLOG.md": bl0.replace(
            "- [ ] `fx/dot` một chấm chạy ngang", "- [~] `fx/dot` một chấm chạy ngang (đang làm: alice)")}), "alice")
        branch(clone, "submit/bob/fx-bad-1.0", {"packages/fx/bad/lumix.json": meta("1.0", name="fx/bad"),
                                                "packages/fx/bad/index.djs": "export function f( {", "README.md": "hijack",
                                                "packages/TESTS/scenes/fx-bad.dom": DOT_DOM}, "bob")
        branch(clone, "submit/carol/fx-dot-0.2.0", pkg("0.2.0"), "carol")      # alice's package once alice is in
        broken = {p.replace("fx/dot", "fx/broken").replace("fx-dot", "fx-broken"): t for p, t in pkg("0.1.0").items()}
        broken["packages/fx/broken/lumix.json"] = meta("0.1.0", name="fx/broken")
        broken["packages/fx/broken/index.djs"] = DOT_DJS.replace("W = max(8, w);", "W = max(8, w)")
        broken["packages/TESTS/scenes/fx-broken.dom"] = DOT_DOM.replace("fx/dot", "fx/broken")
        branch(clone, "submit/dave/fx-broken-0.1.0", broken, "dave")
        main0 = git(origin, "rev-parse", "main").strip()

        v = verdicts(review(clone, dry=True))
        assert v["submit/alice/fx-dot-0.1.0"] == ("pass", []), v
        assert v["submit/bob/fx-bad-1.0"][0] == "fail" and any("README.md: outside" in x for x in v["submit/bob/fx-bad-1.0"][1]), v
        assert v["submit/carol/fx-dot-0.2.0"][0] == "pass", v                  # judged alone against main: a new package
        assert git(origin, "rev-parse", "main").strip() == main0, "the dry run pushed"
        assert v["submit/dave/fx-broken-0.1.0"][0] == "fail" and v["submit/dave/fx-broken-0.1.0"][1][0].startswith("dom2pdp:"), v
        assert len(git(origin, "branch", "--list", "submit/*").split()) == 4

        v = verdicts(review(clone, dry=False))
        assert v["submit/alice/fx-dot-0.1.0"][0] == "pass", v
        assert v["submit/carol/fx-dot-0.2.0"][0] == "fail" and any("belongs to publisher 'alice'" in x
                                                                    for x in v["submit/carol/fx-dot-0.2.0"][1]), v
        assert git(origin, "branch", "--list", "submit/*").split() == [], "branches left"
        assert "fx/dot@0.1.0" in git(origin, "tag").split()
        assert json.loads(git(origin, "show", "main:registry.json"))["packages"]["fx/dot"]["latest"] == "0.1.0"
        cat = json.loads(git(origin, "show", "main:catalog.json"))
        assert [p["name"] for p in cat["packages"]] == ["fx/dot"] and cat["packages"][0]["exports"], cat
        bl = git(origin, "show", "main:BACKLOG.md")
        assert "- [x] `fx/dot` một chấm chạy ngang (xong: alice, 0.1.0)" in bl and "- [ ] `fx/other`" in bl, bl
        log = [json.loads(x) for x in git(origin, "show", "main:reviews/log.jsonl").splitlines()]
        assert [(x["publisher"], x["verdict"]) for x in log] == [("alice", "pass"), ("bob", "fail"), ("carol", "fail"), ("dave", "fail")], log
        assert set(log[1]) >= {"branch", "name", "version", "publisher", "verdict", "reasons", "at"}
        msg = git(origin, "log", "-1", "--format=%an|%B", "main~3")
        assert msg.startswith("alice|fx/dot 0.1.0") and "Publisher: alice" in msg, msg
        assert git(origin, "show", "main:README.md", check=False) == "", "bob's file reached main"
        assert git(origin, "show", "main:packages/fx/bad/lumix.json", check=False) == "", "bob's package reached main"

        git(clone, "fetch", "-q", "origin")
        branch(clone, "submit/alice/fx-dot-0.2.0", pkg("0.2.0"), "alice")
        review(clone, dry=False, reject=("submit/alice/fx-dot-0.2.0", ["looks like fx/sweep"]))
        log = [json.loads(x) for x in git(origin, "show", "main:reviews/log.jsonl").splitlines()]
        assert log[-1]["verdict"] == "fail" and log[-1]["reasons"] == ["looks like fx/sweep"] and log[-1]["name"] == "fx/dot"
        assert json.loads(git(origin, "show", "main:registry.json"))["packages"]["fx/dot"]["latest"] == "0.1.0"
        assert git(origin, "branch", "--list", "submit/*").split() == []
        assert vkey("0.10.0") > vkey("0.9.1")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print("selftest ok")


def main(a):
    if a == ["--selftest"]:
        return selftest()
    repo = a[a.index("--repo") + 1] if "--repo" in a else ROOT
    if "--reject" in a:
        reasons = [a[i + 1] for i, x in enumerate(a) if x == "--reason"]
        if not reasons:
            sys.exit("--reject needs at least one --reason")
        review(repo, "--dry-run" in a, reject=(a[a.index("--reject") + 1], reasons))
        return
    review(repo, "--dry-run" in a, a[a.index("--only") + 1] if "--only" in a else None)


if __name__ == "__main__":
    main(sys.argv[1:])
