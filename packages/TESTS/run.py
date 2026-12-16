#!/usr/bin/env python3
"""Package tests for the first DOM Script 2 libraries (fx/ bg/ border/ typo/ clock/ lumix/slide). Standard library only.

    python3 -I -B packages/TESTS/run.py [--frames 1000] [--only NAME,...] [--keep]

What it does, per scene in packages/TESTS/scenes/*.dom (four-block DOM 2 files that import packages by their real
names, e.g. "fx/rain"):
 1. bakes the scene as written with the real baker (lumix.compiler-runtime/dom/prepare.py --pdom 3) and records the
    exact refusal (today: package names outside lumix/ and lab/ are refused by script.py's loader);
 2. STAGING SHIM: copies every package of this repo into a scratch package root as lab/<kind>-<name> (lumix.json name
    rewritten, nothing else) and rewrites the scene's import specs the same way, then bakes again (--pdom 3);
 3. plays the .pdom on the real runtime with packages/TESTS/host/fxplay.c (built here from the runtime sources):
    FRAMES frames at 16 ms, status of every script, steps per frame avg/max, budget cutoffs, panel hash at frames
    100, FRAMES/2 and FRAMES-1; twice, to check determinism. A scene whose .pdom asks for sys/ natives cannot load
    through rt_scene (no natives there): it is replayed through the .lsb path (prepare.normalize_v2 -> script.py
    -> tests/script_scene.c, which has deterministic fake natives: clock() = 10:00:00 + now);
 4. "only what is used": bakes scenes/combo-rain-snow.dom (rain + snow while every package is installed) and
    searches its .pdom for the debug-name tag (<tag>__) of every other package; .pdom size with 1 (size-1.dom),
    2 (combo-rain-snow.dom) and 5 (size-5.dom) effects;
 5. version pinning: scenes/pin-*.dom (fx/rain@9.9.9 through <use>, the installed 1.0.0 through <use>, and
    "fx/rain@9.9.9" in the import itself), as written and staged; prints what the baker says.
Prints one table. Build products go to $FXTEST_BUILD (default /tmp/lumix-fxtests), never into a repo.
"""
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PKG = os.path.dirname(HERE)                                   # lumix.dom-lib/packages
ROOT = os.path.dirname(os.path.dirname(PKG))                  # parent of the repos (lumix.compiler-runtime is a sibling: $LUMIX_CR)
CR = os.environ.get("LUMIX_CR", os.path.join(ROOT, "lumix.compiler-runtime"))
DOM = os.path.join(CR, "dom")
RT = os.path.join(CR, "runtime")
BUILD = os.environ.get("FXTEST_BUILD", "/tmp/lumix-fxtests")
KINDS = ("fx", "bg", "border", "typo", "clock")
EXTRA = tuple(sorted("lumix/" + n for n in os.listdir(os.path.join(PKG, "lumix"))
                    if os.path.isfile(os.path.join(PKG, "lumix", n, "lumix.json"))))  # every lumix/* package


def sh(cmd, env=None, cwd=None):
    p = subprocess.run(cmd, capture_output=True, text=True, env=env, cwd=cwd)
    return p.returncode, (p.stdout + p.stderr).strip()


def own_packages():
    """[(real name, directory)] of the packages this test suite covers."""
    out = []
    for k in KINDS:
        d = os.path.join(PKG, k)
        if os.path.isdir(d):
            out += [(f"{k}/{n}", os.path.join(d, n)) for n in sorted(os.listdir(d))
                    if os.path.isfile(os.path.join(d, n, "lumix.json"))]
    for n in EXTRA:
        if os.path.isfile(os.path.join(PKG, n, "lumix.json")):
            out.append((n, os.path.join(PKG, n)))
    return out


def staged(name):
    """fx/rain -> lab/fx-rain (the loader accepts lumix/<x> and lab/<x> only); lumix/slide stays."""
    return name if name.startswith("lumix/") else "lab/" + name.replace("/", "-")


def stage(pkgs):
    root = os.path.join(BUILD, "packages")
    shutil.rmtree(root, ignore_errors=True)
    for name, d in pkgs:
        dst = os.path.join(root, *staged(name).split("/"))
        shutil.copytree(d, dst, ignore=shutil.ignore_patterns("pending", "README.md"))
        meta_p = os.path.join(dst, "lumix.json")
        with open(meta_p, encoding="utf-8") as f:
            meta = f.read()
        with open(meta_p, "w", encoding="utf-8") as f:
            f.write(meta.replace(f'"name": "{name}"', f'"name": "{staged(name)}"'))
        for fn in os.listdir(dst):  # imports between our own packages
            if fn.endswith(".djs"):
                p = os.path.join(dst, fn)
                with open(p, encoding="utf-8") as f:
                    t = f.read()
                with open(p, "w", encoding="utf-8") as f:
                    f.write(rewrite(t, pkgs))
    return root


def rewrite(text, pkgs):
    for name, _ in pkgs:
        text = re.sub(r'(["\'])' + re.escape(name) + r'(@[0-9.]+)?\1', lambda m: m.group(1) + staged(name) + (
            m.group(2) or "") + m.group(1), text)
        text = text.replace(f"{name}:", f"{staged(name)}:")  # <description> packages: pins
    return re.sub(r'"\./glue_([a-z0-9]+)\.djs"', r'"lab/glue-\1"', text)


def glue_package(path, proot, pkgs):
    """STAGING SHIM 2: prepare.py --pdom 3 gives script.py no base_dir, so a scene's own "./x.djs" cannot be found
    in a bake. Each scenes/glue_<x>.djs is staged as the package lab/glue-<x> and the scenes' "./glue_<x>.djs"
    imports are rewritten to it (rewrite())."""
    nm = os.path.basename(path)[5:-4]
    d = os.path.join(proot, "lab", "glue-" + nm)
    os.makedirs(d, exist_ok=True)
    with open(path, encoding="utf-8") as f:
        t = f.read()
    with open(os.path.join(d, "index.djs"), "w", encoding="utf-8") as f:
        f.write(rewrite(t, pkgs))
    with open(os.path.join(d, "lumix.json"), "w", encoding="utf-8") as f:
        f.write('{"name": "lab/glue-%s", "version": "1.0.0", "lang": "2.0", "script": "index.djs", "native": []}\n' % nm)


def build_player():
    os.makedirs(BUILD, exist_ok=True)
    exe = os.path.join(BUILD, "fxplay")
    srcs = [os.path.join(HERE, "host", "fxplay.c"), os.path.join(RT, "scene", "rt_scene.c"),
            os.path.join(RT, "src", "rt_script.c"), os.path.join(RT, "tests", "script_scene.c"),
            os.path.join(RT, "src", "rt_load.c"), os.path.join(RT, "src", "rt.c"), os.path.join(RT, "src", "rt_font.c"),
            os.path.join(RT, "src", "rt_font_vi.c")]
    if os.path.isfile(exe) and all(os.path.getmtime(s) < os.path.getmtime(exe) for s in srcs):
        return exe
    rc, out = sh([os.environ.get("CC", "cc"), "-std=c11", "-Wall", "-Wextra", "-Werror", "-O2",
                  "-I" + os.path.join(RT, "include"), "-I" + os.path.join(CR, "include"), "-I" + os.path.join(RT, "src"),
                  "-I" + os.path.join(RT, "tests"), "-o", exe] + srcs)
    if rc:
        sys.exit("fxplay build failed:\n" + out)
    return exe


def bake(src_path, out, env):
    rc, msg = sh([sys.executable, "-I", "-B", os.path.join(DOM, "prepare.py"), src_path, out, "--pdom", "3"], env=env)
    if rc or not os.path.isfile(out):
        return None, first_line(msg)
    return os.path.getsize(out), ""


def first_line(msg):
    for ln in msg.splitlines():
        if ln.strip():
            return ln.strip()[:220]
    return "(no message)"


def to_lsb(src_path, out, env):
    """.lsb through the 1.x-shaped text of prepare.normalize_v2 (the same text --pdom 3 compiles)."""
    sys.path.insert(0, DOM)
    try:
        import prepare  # noqa: E402  (the real baker module, read-only use)
        with open(src_path, encoding="utf-8") as f:
            text, info = prepare.normalize_v2(f.read())
    finally:
        sys.path.pop(0)
    # normalize_v2 takes the scripts out of the text (--pdom 3 compiles them apart): script.py needs them back
    tags = "".join(('<script for="%s">' % x["canvas"] if x["canvas"] else "<script>") + x["src"] + "</script>"
                   for x in info["scripts"])
    text = text.replace("</program>", tags + "</program>", 1)
    tmp = out[:-4] + ".v1.dom"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(text)
    rc, msg = sh([sys.executable, "-I", "-B", os.path.join(DOM, "script.py"), tmp, out], env=env)
    return (None, first_line(msg)) if rc else (os.path.getsize(out), "")


def play(exe, kind, path, frames, marks=None):
    marks = marks or [100, frames // 2, frames - 1]
    rc, out = sh([exe, kind, path, str(frames)] + [str(m) for m in marks])
    kv = dict(t.split("=", 1) for t in out.split() if "=" in t)
    return kv, out


def main():
    args = sys.argv[1:]
    frames = int(args[args.index("--frames") + 1]) if "--frames" in args else 1000
    only = set(args[args.index("--only") + 1].split(",")) if "--only" in args else None
    pkgs = own_packages()
    proot = stage(pkgs)
    env = dict(os.environ, LUMIX_PACKAGES=proot)
    env.pop("LUMIX_ROOT", None)
    exe = build_player()
    sdir = os.path.join(HERE, "scenes")
    work = os.path.join(BUILD, "scenes")
    shutil.rmtree(work, ignore_errors=True)
    os.makedirs(work)
    for fn in os.listdir(sdir):  # scene-side glue modules (import "./glue_x.djs"): see glue_package()
        if fn.endswith(".djs"):
            glue_package(os.path.join(sdir, fn), proot, pkgs)
    rows, notes = [], []
    real_refusal = None
    for fn in sorted(os.listdir(sdir)):
        if not fn.endswith(".dom") or fn.startswith(("pin-", "size-")):
            continue
        name = fn[:-4]
        if only and name not in only:
            continue
        src = os.path.join(sdir, fn)
        with open(src, encoding="utf-8") as f:
            text = f.read()
        n0, e0 = bake(src, os.path.join(work, name + ".real.pdom"), env)  # as written (real names)
        if n0 is None and real_refusal is None and 'from "' in text:
            real_refusal = e0
        sp = os.path.join(work, fn)
        with open(sp, "w", encoding="utf-8") as f:
            f.write(rewrite(text, pkgs))
        size, err = bake(sp, os.path.join(work, name + ".pdom"), env)
        row = dict(scene=name, real="ok" if n0 else "refused", bake="ok" if size else "REFUSED", size=size or "-", path="-", status="-", avg="-",
                   max="-", cut="-", changes="-", determ="-")
        if size is None:
            notes.append(f"{name}: bake refused: {err}")
            rows.append(row)
            continue
        mk = re.search(r"marks: ([0-9 ]+)", text)  # a scene may pick its own three frames (<!-- marks: a b c -->)
        marks = [int(x) for x in mk.group(1).split()] if mk and frames == 1000 else None
        kv, raw = play(exe, "pdom", os.path.join(work, name + ".pdom"), frames, marks)
        row["path"] = "pdom"
        if kv.get("status", "").startswith("load:"):
            notes.append(f"{name}: .pdom load refused by rt_scene ({kv['status']}); replayed via .lsb (fake natives)")
            n2, err2 = to_lsb(sp, os.path.join(work, name + ".lsb"), env)
            if n2 is None:
                notes.append(f"{name}: .lsb refused: {err2}")
                row["status"] = kv["status"]
                rows.append(row)
                continue
            kv, raw = play(exe, "lsb", os.path.join(work, name + ".lsb"), frames, marks)
            row["path"] = "lsb"
        kv2, _ = play(exe, row["path"], os.path.join(work, name + "." + row["path"]), frames, marks)
        hs = [v for k, v in sorted(kv.items(), key=lambda x: int(x[0][1:]) if x[0][0] == "h" and x[0][1:].isdigit()
                                   else -1) if k[0] == "h" and k[1:].isdigit()]
        hs2 = [v for k, v in kv2.items() if k[0] == "h" and k[1:].isdigit()]
        row.update(status=kv.get("status", raw[:40]), avg=kv.get("avg", "-"), max=kv.get("max", "-"),
                   cut=kv.get("cut", "-"), changes="yes" if len(set(hs)) == len(hs) and hs else "NO " + "/".join(hs),
                   determ="yes" if sorted(hs) == sorted(hs2) else "NO")
        if name.startswith("base-"):
            row["changes"] = "(baseline)"
        rows.append(row)
    cols = ["scene", "real", "bake", "size", "path", "status", "avg", "max", "cut", "changes", "determ"]
    head = {"real": "as written", "bake": "staged", "size": ".pdom B", "avg": "steps avg", "max": "steps max", "cut": "cutoffs", "changes": "3 hashes differ",
            "determ": "2 runs equal"}
    wid = {c: max(len(head.get(c, c)), *(len(str(r[c])) for r in rows)) if rows else len(c) for c in cols}
    print(f"frames per run: {frames} (16 ms each); hashes at frames 100, {frames // 2}, {frames - 1} unless the scene "
          "names its own (<!-- marks: a b c -->)")
    print(" | ".join(head.get(c, c).ljust(wid[c]) for c in cols))
    print("-+-".join("-" * wid[c] for c in cols))
    for r in rows:
        print(" | ".join(str(r[c]).ljust(wid[c]) for c in cols))
    print()
    print(f"as written = bake with the real package names; first refusal: {real_refusal}")
    for n in notes:
        print("note:", n)
    if not only:
        only_used(pkgs, env, work, exe)
        pinning(pkgs, env, work)
    if "--keep" not in args:
        pass  # build products stay in $FXTEST_BUILD for inspection; nothing is written to the repos


def tag_of(name):  # the module tag script.py gives a package's names in the .pdom debug table: "<tag>__name"
    return staged(name).split("/")[-1].replace("-", "_")


def only_used(pkgs, env, work, exe):
    print()
    print("only what is used:")
    sizes = []
    for fn in ("size-1.dom", "combo-rain-snow.dom", "size-5.dom"):
        src = os.path.join(HERE, "scenes", fn)
        if not os.path.isfile(src):
            continue
        with open(src, encoding="utf-8") as f:
            text = f.read()
        used = re.findall(r'from "([a-z]+/[a-z0-9-]+)"', text)
        for g in re.findall(r'from "\./([a-z0-9_]+\.djs)"', text):  # packages reached through glue files
            with open(os.path.join(HERE, "scenes", g), encoding="utf-8") as f:
                used += re.findall(r'from "([a-z]+/[a-z0-9-]+)"', f.read())
        used = sorted(set(used))
        sp = os.path.join(work, fn)
        with open(sp, "w", encoding="utf-8") as f:
            f.write(rewrite(text, pkgs))
        out = os.path.join(work, fn[:-4] + ".pdom")
        size, err = bake(sp, out, env)
        if size is None:
            print(f"  {fn}: bake refused: {err}")
            continue
        with open(out, "rb") as f:
            b = f.read()
        found = [n for n, _ in pkgs if (tag_of(n) + "__").encode() in b]
        foreign = [n for n in found if n not in used]
        missing = [n for n in used if n not in found]
        sizes.append((len(used), size))
        kv, _ = play(exe, "pdom", out, 1000)
        print(f"  {fn}: imports {', '.join(used)}; .pdom {size} B; plays: {kv.get('status')} steps avg {kv.get('avg')} "
              f"max {kv.get('max')}; package tags found in the .pdom: "
              f"{', '.join(found) or 'none'}; tags of other installed packages: {', '.join(foreign) or 'NONE'}"
              f"{'; MISSING ' + ', '.join(missing) if missing else ''}")
    if sizes:
        print("  .pdom size by number of effects: " + ", ".join(f"{n} -> {s} B" for n, s in sizes))
    print(f"  installed packages at the time: {len(pkgs)}")


def pinning(pkgs, env, work):
    print()
    print("version pinning:")
    for fn in sorted(os.listdir(os.path.join(HERE, "scenes"))):
        if not fn.startswith("pin-"):
            continue
        src = os.path.join(HERE, "scenes", fn)
        with open(src, encoding="utf-8") as f:
            text = f.read()
        n0, e0 = bake(src, os.path.join(work, fn + ".real.pdom"), env)
        sp = os.path.join(work, fn)
        with open(sp, "w", encoding="utf-8") as f:
            f.write(rewrite(text, pkgs))
        n1, e1 = bake(sp, os.path.join(work, fn[:-4] + ".pdom"), env)
        print(f"  {fn} as written: {'BAKED ' + str(n0) + ' B' if n0 else 'refused: ' + e0}")
        print(f"  {fn} staged:     {'BAKED ' + str(n1) + ' B' if n1 else 'refused: ' + e1}")


if __name__ == "__main__":
    main()
