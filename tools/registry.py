#!/usr/bin/env python3
"""registry.json of lumix.dom-lib: one entry per package version, with sha256 of every file. Standard library only.

    python3 -I tools/registry.py --write      scan packages/**/lumix.json and rewrite registry.json
    python3 -I tools/registry.py --check      exit 1 when registry.json is stale, a released version changed
                                              (compared with git HEAD), a version was dropped, or a lumix.json is invalid
    python3 -I tools/registry.py --selftest

Files of a package = every file under its directory except README.md, __pycache__, .DS_Store.
Combined sha256 = sha256 of the text "<sha256>  <path>\n" per file (path relative to the package), sorted by path.
A version that is already in HEAD's registry.json is released: its files must not change (raise the version instead).
Versions that are in registry.json but no longer on disk are kept by --write (fetch them by tag <name>@<version>); a
package with no version left on disk gets "removed": true (not offered any more, old pins still resolve).
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP = {"README.md", ".DS_Store"}
NAME = re.compile(r"^[a-z0-9][a-z0-9-]*/[a-z0-9][a-z0-9-]*$")  # <kind>/<name>, as script.py PKG_NAME
SEMVER = re.compile(r"^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?$")
try:  # features a package may need from the compiler / runtime ("needs" of lumix.json)
    with open(os.path.join(ROOT, "tools", "rules.json"), encoding="utf-8") as _f:
        NEEDS = tuple(json.load(_f).get("needs", {}))
except (OSError, ValueError):
    NEEDS = ()


def sha(b):
    return hashlib.sha256(b).hexdigest()


def vkey(v):
    m = SEMVER.match(v)
    return (int(m[1]), int(m[2]), int(m[3]), m[4] is None, m[4] or "")


def scan(root):
    """-> (registry dict computed from disk, [errors])."""
    pk, errs, pkgs = os.path.join(root, "packages"), [], {}
    for dp, dn, fn in os.walk(pk):
        dn[:] = sorted(d for d in dn if d not in ("__pycache__", "TESTS"))
        if "lumix.json" not in fn:
            continue
        rel = os.path.relpath(dp, root).replace(os.sep, "/")
        try:
            with open(os.path.join(dp, "lumix.json"), encoding="utf-8") as f:
                m = json.load(f)
        except ValueError as e:
            errs.append(f"{rel}/lumix.json: invalid JSON ({e})")
            continue
        name, ver = m.get("name"), m.get("version")
        files = {}
        for d2, dn2, fn2 in os.walk(dp):
            dn2[:] = [d for d in dn2 if d != "__pycache__"]
            for f in fn2:
                if f not in SKIP:
                    p = os.path.join(d2, f)
                    with open(p, "rb") as fh:
                        files[os.path.relpath(p, dp).replace(os.sep, "/")] = sha(fh.read())
        for k in ("name", "version", "description"):
            if not isinstance(m.get(k), str) or not m.get(k):
                errs.append(f"{rel}/lumix.json: missing field '{k}'")
        # script is required when the package has a .djs; a CSS-only package (lumix/base) has none
        if not m.get("script") and any(f.endswith(".djs") for f in files):
            errs.append(f"{rel}/lumix.json: missing field 'script'")
        if m.get("script") and m["script"] not in files:
            errs.append(f"{rel}/lumix.json: script '{m['script']}' not found")
        if isinstance(name, str) and not (NAME.match(name) and rel == "packages/" + name):
            errs.append(f"{rel}/lumix.json: name '{name}' must be <kind>/<name> and match the directory")
        if isinstance(ver, str) and not SEMVER.match(ver):
            errs.append(f"{rel}/lumix.json: version '{ver}' is not semver")
        nd = m.get("needs", [])
        if not isinstance(nd, list) or any(x not in NEEDS for x in nd):
            errs.append(f"{rel}/lumix.json: needs must be a list of {', '.join(sorted(NEEDS))} (tools/rules.json)")
        if errs and any(e.startswith(rel + "/") for e in errs):
            continue
        comb = "".join(f"{h}  {p}\n" for p, h in sorted(files.items()))
        e = pkgs.setdefault(name, {"versions": {}})["versions"]
        if ver in e:
            errs.append(f"{rel}: {name}@{ver} also at {e[ver]['path']}")
        e[ver] = {"path": rel, "tag": f"{name}@{ver}", "files": dict(sorted(files.items())), "sha256": sha(comb.encode())}
    return pkgs, errs


def merged(disk, old):
    """disk wins for its versions; versions only in the old registry are kept; a package gone from disk is "removed"."""
    out = {}
    for n in sorted(set(disk) | set((old or {}).get("packages", {}))):
        vs = dict(((old or {}).get("packages", {}).get(n) or {}).get("versions", {}))
        vs.update(disk.get(n, {}).get("versions", {}))
        out[n] = {"versions": dict(sorted(vs.items(), key=lambda kv: vkey(kv[0]))), "latest": max(vs, key=vkey)}
        if n not in disk:  # deleted from packages/: released versions stay listed (old pins), the store hides it
            out[n]["removed"] = True
    return {"schema": 1, "packages": out}


def dump(reg):
    return json.dumps(reg, indent=2, sort_keys=True, ensure_ascii=False) + "\n"


def load(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def git_head_registry(root):
    p = subprocess.run(["git", "-C", root, "show", "HEAD:registry.json"], capture_output=True, text=True)
    try:
        return json.loads(p.stdout) if p.returncode == 0 else None
    except ValueError:
        return None


def check(root, head):
    """-> [errors]. head = registry.json as committed (None before the first commit)."""
    disk, errs = scan(root)
    cur = load(os.path.join(root, "registry.json"))
    if cur is None:
        return errs + ["registry.json missing or invalid: run --write"]
    want = merged(disk, cur)
    if want != cur:
        errs.append("registry.json differs from the files on disk: run --write")
    for n, p in ((head or {}).get("packages", {})).items():
        for v, e in p["versions"].items():
            now = cur["packages"].get(n, {}).get("versions", {}).get(v)
            if now is None:
                errs.append(f"{n}@{v} was released and is gone from registry.json")
            elif v in disk.get(n, {}).get("versions", {}) and disk[n]["versions"][v]["sha256"] != e["sha256"]:
                errs.append(f"{n}@{v} is released and its files changed: raise the version")
            elif now["sha256"] != e["sha256"]:
                errs.append(f"{n}@{v} is released and registry.json changed its sha256")
    return errs


def selftest():
    def mk(root, files):
        for p, t in files.items():
            os.makedirs(os.path.dirname(os.path.join(root, p)), exist_ok=True)
            with open(os.path.join(root, p), "w") as f:
                f.write(t)

    meta = lambda v: json.dumps({"name": "fx/a", "version": v, "description": "d", "script": "index.djs"})
    with tempfile.TemporaryDirectory() as r:
        mk(r, {"packages/fx/a/lumix.json": meta("1.0.0"), "packages/fx/a/index.djs": "x", "packages/fx/a/README.md": "r"})
        assert check(r, None), "no registry.json must fail"
        reg, errs = scan(r)
        assert not errs, errs
        mk(r, {"registry.json": dump(merged(reg, None))})
        assert check(r, None) == [], check(r, None)
        head = load(os.path.join(r, "registry.json"))
        mk(r, {"packages/fx/a/README.md": "changed"})            # README is not hashed
        assert check(r, head) == []
        mk(r, {"packages/fx/a/index.djs": "y"})                  # released file changed
        e = check(r, head)
        assert any("differs" in x for x in e) and any("raise the version" in x for x in e), e
        mk(r, {"packages/fx/a/lumix.json": meta("1.0.1")})       # raise the version: ok after --write
        reg, errs = scan(r)
        mk(r, {"registry.json": dump(merged(reg, load(os.path.join(r, "registry.json"))))})
        assert check(r, head) == [], check(r, head)
        cur = load(os.path.join(r, "registry.json"))
        assert cur["packages"]["fx/a"]["latest"] == "1.0.1" and "1.0.0" in cur["packages"]["fx/a"]["versions"]
        assert "removed" not in cur["packages"]["fx/a"]
        cur = merged({}, cur)                                     # package deleted from disk: kept, marked removed
        assert cur["packages"]["fx/a"]["removed"] and "1.0.1" in cur["packages"]["fx/a"]["versions"]
        mk(r, {"packages/fx/b/lumix.json": json.dumps({"name": "fx/b", "version": "1.0"}), "packages/fx/b/index.djs": ""})
        e = check(r, head)
        assert any("not semver" in x for x in e) and any("'description'" in x for x in e) and any("'script'" in x for x in e), e
    assert vkey("1.10.0") > vkey("1.9.0") and vkey("1.0.0") > vkey("1.0.0-rc1")
    print("selftest ok")


def main(a):
    if a == ["--selftest"]:
        return selftest()
    if a == ["--write"]:
        disk, errs = scan(ROOT)
        if errs:
            sys.exit("\n".join(errs))
        p = os.path.join(ROOT, "registry.json")
        text = dump(merged(disk, load(p)))  # read before open(p, "w") truncates it
        with open(p, "w", encoding="utf-8") as f:
            f.write(text)
        print(f"registry.json: {len(disk)} packages")
        return
    if a == ["--check"]:
        errs = check(ROOT, git_head_registry(ROOT))
        if errs:
            sys.exit("\n".join(errs))
        print("registry ok")
        return
    sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
