#!/usr/bin/env python3
"""Package tests of lumix.dom-lib on the card's runtime (dp). Standard library only.

    LUMIX_CR=<lumix.compiler-runtime> python3 -I -B packages/TESTS/run.py [--frames 1000] [--only NAME,...] [--keep]

Per scene packages/TESTS/scenes/*.dom (pin-* apart), importing packages by their real names ("bg/stars"):
 1. CR v2/compiler/dom2pdp.py --embed --map, LUMIX_PACKAGES = this repo's packages/ -> .pdp [+ .dpv]; a refusal fails.
 2. CR v2/build/dpv_play (the card's dp + script VM on the host, built with make -C <CR>/v2 build/dpv_play; sys/
    natives = CR v2/web/natives.h: fake clock 2026-12-17 08:00:00 local + frame time, no network) plays FRAMES frames
    of 16 ms, twice: stopped scripts, max VM steps in a frame, budget cutoffs, hash at frames 100, FRAMES/2, FRAMES-1
    (or the scene's own <!-- marks: a b c -->), hash of all frames. Fails: a script stops, a cutoff, the runs differ.
    A scene whose packages need a feature (lumix.json "needs": clip, text-fill, text-warp) that LUMIX_CR does not have
    yet (cr_features: read from its sources) is listed SKIP with a note, not failed.
 3. only what is used: size-1, combo-stars-chase, size-4 (1, 2, 4 packages): the module tags of the script map
    (<tag>__name) are those of the imported packages only; .dpv size by number of packages.
 4. version pinning: pin-100 (installed version, dummy sha256) refused for its hash; a copy locked with
    prepare.py --lock bakes; pin-999 and pin-import (bg/stars@9.9.9, not installed) refused.
Prints one table; exit 1 on any failure. Products go to a fresh directory per run (under $FXTEST_BUILD when set, else
the system temporary directory), removed at the end unless --keep. Nothing is written to the repos.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
PKG = os.path.dirname(HERE)                                   # lumix.dom-lib/packages
ROOT = os.path.dirname(os.path.dirname(PKG))                  # parent of the repos (lumix.compiler-runtime is a sibling: $LUMIX_CR)
CR = os.environ.get("LUMIX_CR", os.path.join(ROOT, "lumix.compiler-runtime"))
V2 = os.path.join(CR, "v2")
DOM2PDP = os.path.join(V2, "compiler", "dom2pdp.py")
PLAYER = os.path.join(V2, "build", "dpv_play")
SCENES = os.path.join(HERE, "scenes")


NEEDS = ("clip", "text-fill", "text-warp")  # lumix.json "needs": features of the compiler / runtime (tools/rules.json)


def cr_features():
    """the "needs" features the compiler of LUMIX_CR has (read from its sources: no build, no run)."""
    def text(*p):
        try:
            with open(os.path.join(CR, *p), encoding="utf-8") as f:
                return f.read()
        except OSError:
            return ""
    script, d2p = text("dom", "script.py"), text("v2", "compiler", "dom2pdp.py")
    have = set()
    if '"clip_w"' in script and "DP_LF_CLIP" in text("v2", "include", "lmx_dp.h"):
        have.add("clip")
    if '"fill_x"' in script and "def fill_map" in d2p:
        have.add("text-fill")
    if '"warp_amp"' in script and "def text_warp" in d2p:
        have.add("text-warp")
    return have


def needs_of(scene):
    """the features the packages a scene imports need (their lumix.json "needs")."""
    out = set()
    for n in imports_of(scene):
        try:
            with open(os.path.join(PKG, n, "lumix.json"), encoding="utf-8") as f:
                out |= set(json.load(f).get("needs") or [])
        except (OSError, ValueError):
            pass
    return out


def sh(cmd, env=None):
    p = subprocess.run(cmd, capture_output=True, text=True, env=env)
    return p.returncode, (p.stdout + p.stderr).strip()


def lib_env():
    env = dict(os.environ, LUMIX_PACKAGES=PKG)
    env.pop("LUMIX_ROOT", None)
    return env


def build_player():
    rc, out = sh(["make", "-s", "-C", V2, "build/dpv_play"])
    if rc:
        sys.exit("make build/dpv_play failed:\n" + out)
    return PLAYER


def own_packages():
    """[real name] of every package of this repo."""
    out = []
    for dp, dn, fn in os.walk(PKG):
        dn[:] = sorted(d for d in dn if d != "TESTS")
        if "lumix.json" in fn:
            out.append(os.path.relpath(dp, PKG).replace(os.sep, "/"))
    return sorted(out)


def first_error(msg):
    lines = [ln.strip() for ln in msg.splitlines() if ln.strip() and "warning" not in ln]
    return (lines[-1] if lines else "(no message)")[:220]


def compile_scene(src, base, work, extra=()):
    """dom2pdp -> base.pdp [+ base.dpv]; (ok, message)."""
    for x in (".pdp", ".dpv"):
        if os.path.exists(base + x):
            os.remove(base + x)
    rc, msg = sh([sys.executable, "-I", "-B", DOM2PDP, src, "-o", base, "--build", os.path.join(work, "fontbuild")]
                 + list(extra), env=lib_env())
    return rc == 0 and os.path.isfile(base + ".pdp"), msg


def play(base, frames, marks):
    """One dpv_play run: {status, hashes, max, cut, sum}."""
    dpv = base + ".dpv" if os.path.isfile(base + ".dpv") else "-"
    rc, out = sh([PLAYER, base + ".pdp", dpv, "--end", str((frames - 1) * 16), "--marks", ",".join(str(m * 16) for m in marks)])
    lines = out.splitlines()
    kv = {}
    for ln in lines:
        if ln.startswith(("sum ", "vm ")):
            kv.update(t.split("=", 1) for t in ln.split()[1:] if "=" in t)
    stop = [ln for ln in lines if ln.startswith(("script_stopped", "refused"))]
    return dict(status="ok" if rc == 0 and not stop else ("; ".join(stop) or "exit %d" % rc),
                hashes=[ln.split()[2] for ln in lines if ln.startswith("mark ")],
                max=kv.get("max_steps", "-"), cut=kv.get("cutoffs", "0" if dpv == "-" else "-"),  # no script: no VM
                sum=kv.get("sumhash", "-"))


def size(p):
    return os.path.getsize(p) if os.path.isfile(p) else "-"


def tag_of(name):  # the module tag of a package's names in the script map: "<tag>__name"
    return name.split("/")[-1].replace("-", "_")


def main():
    args = sys.argv[1:]
    frames = int(args[args.index("--frames") + 1]) if "--frames" in args else 1000
    only = set(args[args.index("--only") + 1].split(",")) if "--only" in args else None
    build_player()
    parent = os.environ.get("FXTEST_BUILD")
    if parent:
        os.makedirs(parent, exist_ok=True)
    work = tempfile.mkdtemp(prefix="dom-lib-tests-", dir=parent)
    try:
        bad = run_all(work, frames, only)
    finally:
        if "--keep" in args:
            print("products kept in", work)
        else:
            shutil.rmtree(work, ignore_errors=True)
    print("FAILED: %d" % bad if bad else "all OK")
    return 1 if bad else 0


def run_all(work, frames, only):
    rows, notes, bad = [], [], 0
    have = cr_features()
    for fn in sorted(os.listdir(SCENES)):
        if not fn.endswith(".dom") or fn.startswith("pin-"):
            continue
        name = fn[:-4]
        if only and name not in only:
            continue
        src = os.path.join(SCENES, fn)
        base = os.path.join(work, name)
        miss = sorted(needs_of(src) - have)
        if miss:  # a package needs a compiler / runtime feature this LUMIX_CR does not have yet: not a failure
            rows.append(dict(scene=name, pdp="-", dpv="-", status="SKIP", max="-", cut="-", changes="-", determ="-"))
            notes.append(f"{name}: skipped, LUMIX_CR lacks {', '.join(miss)} (lumix.json needs)")
            continue
        ok, msg = compile_scene(src, base, work, ("--embed", "--map"))
        row = dict(scene=name, pdp=size(base + ".pdp"), dpv=size(base + ".dpv"), status="-", max="-", cut="-",
                   changes="-", determ="-")
        if not ok:
            row["status"] = "REFUSED"
            notes.append(f"{name}: dom2pdp: {first_error(msg)}")
            rows.append(row)
            bad += 1
            continue
        with open(src, encoding="utf-8") as f:
            mk = re.search(r"marks: ([0-9 ]+)", f.read())  # a scene may pick its own three frames
        marks = [int(x) for x in mk.group(1).split()] if mk and frames == 1000 else [100, frames // 2, frames - 1]
        r1, r2 = play(base, frames, marks), play(base, frames, marks)
        hs = r1["hashes"]
        row.update(status=r1["status"], max=r1["max"], cut=r1["cut"],
                   changes="(baseline)" if name.startswith("base-") else
                   "yes" if hs and len(set(hs)) == len(hs) else "NO " + "/".join(hs),
                   determ="yes" if (r1["hashes"], r1["sum"]) == (r2["hashes"], r2["sum"]) and hs else "NO")
        bad += row["status"] != "ok" or row["cut"] != "0" or row["determ"] != "yes"
        rows.append(row)
    cols = ["scene", "pdp", "dpv", "status", "max", "cut", "changes", "determ"]
    head = {"pdp": ".pdp B", "dpv": ".dpv B", "max": "steps max", "cut": "cutoffs", "changes": "3 hashes differ",
            "determ": "2 runs equal"}
    wid = {c: max([len(head.get(c, c))] + [len(str(r[c])) for r in rows]) for c in cols}
    print(f"dpv_play, {frames} frames of 16 ms per run; hashes at frames 100, {frames // 2}, {frames - 1} unless the "
          "scene names its own (<!-- marks: a b c -->)")
    print(" | ".join(head.get(c, c).ljust(wid[c]) for c in cols))
    print("-+-".join("-" * wid[c] for c in cols))
    for r in rows:
        print(" | ".join(str(r[c]).ljust(wid[c]) for c in cols))
    for n in notes:
        print("note:", n)
    if not only:
        bad += only_used(work)
        bad += pinning(work)
    return bad


def imports_of(path):
    """Packages a scene or module imports, with what those import in turn (glue files, package dependencies)."""
    with open(path, encoding="utf-8") as f:
        text = f.read()
    used = []
    for n in re.findall(r'from "([a-z]+/[a-z0-9-]+)"', text):
        dep = os.path.join(PKG, n, "index.djs")
        used += [n] + (imports_of(dep) if os.path.isfile(dep) else [])
    for g in re.findall(r'from "\./([a-z0-9_]+\.djs)"', text):  # packages reached through glue files
        used += imports_of(os.path.join(SCENES, g))
    return used


def only_used(work):
    print()
    print("only what is used:")
    bad, sizes = 0, []
    tags = {tag_of(n) for n in own_packages()}
    for name in ("size-1", "combo-stars-chase", "size-4"):
        mp = os.path.join(work, name + ".map")
        if not os.path.isfile(mp):
            print(f"  {name}: no script map (refused above)")
            bad += 1
            continue
        used = sorted(set(imports_of(os.path.join(SCENES, name + ".dom"))))
        with open(mp, encoding="utf-8") as f:
            found = sorted(set(re.findall(r"\b([a-z0-9_]+)__", f.read())) & tags)
        want = sorted({tag_of(n) for n in used})
        foreign = [t for t in found if t not in want]  # a used package may leave no name (all inlined): only foreign counts
        bad += bool(foreign)
        dpv = size(os.path.join(work, name + ".dpv"))
        sizes.append((len(used), dpv))
        print(f"  {name}: imports {', '.join(used)}; .dpv {dpv} B; tags in the map: {', '.join(found)}; "
              f"other packages: {', '.join(foreign) or 'none'}")
    print("  .dpv size by number of imports: " + ", ".join(f"{n} -> {s} B" for n, s in sizes))
    print(f"  installed packages: {len(own_packages())}")
    return bad


def pinning(work):
    print()
    print("version pinning:")
    bad = 0

    def case(label, src, want):  # want: None = bakes, else a piece of the refusal
        nonlocal bad
        ok, msg = compile_scene(src, os.path.join(work, "pin"), work)
        good = ok if want is None else (not ok and want in msg)
        bad += not good
        print(f"  {label}: {'baked' if ok else 'refused: ' + first_error(msg)} ({'ok' if good else 'WRONG'})")

    pin100 = os.path.join(SCENES, "pin-100.dom")
    case("pin-100 as written (dummy sha256)", pin100, "sha256")
    locked = os.path.join(work, "pin-100-locked.dom")
    shutil.copy(pin100, locked)
    rc, msg = sh([sys.executable, "-I", "-B", os.path.join(CR, "dom", "prepare.py"), locked, "--lock", "--packages", PKG],
                 env=lib_env())
    if rc:
        bad += 1
        print("  pin-100 --lock failed: " + first_error(msg))
    else:
        case("pin-100 locked (prepare.py --lock)", locked, None)
    case("pin-999 (<use> bg/stars@9.9.9)", os.path.join(SCENES, "pin-999.dom"), "bg/stars@9.9.9")
    case("pin-import (import bg/stars@9.9.9)", os.path.join(SCENES, "pin-import.dom"), "bg/stars@9.9.9")
    return bad


if __name__ == "__main__":
    sys.exit(main())
