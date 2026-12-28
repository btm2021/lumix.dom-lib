#!/usr/bin/env python3
"""catalog.json of lumix.dom-lib: one line of facts per package (latest version) so an agent sees what exists before it
writes a new one. Generated from registry.json + each package's lumix.json and script; standard library only.

    python3 -I tools/catalog.py --write      rewrite catalog.json
    python3 -I tools/catalog.py --check      exit 1 when catalog.json is not what --write would write
    python3 -I tools/catalog.py --selftest

Entry: name, kind (part before '/'), version (latest), description, kind of register (background, effect, text-effect...),
params (lumix.json), requires, needs (compiler / runtime features, tools/rules.json), exports (the export lines of the script, signature only), cost (lumix.json, as measured),
preview (path in the repo, or null), tag. Packages marked "removed" in registry.json are left out.
"""
import json
import os
import re
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXPORT = re.compile(r"^export\s+(function\s+[A-Za-z_]\w*\s*\([^)]*\)(?:\s*:\s*[\w\[\]()]+)?|const\s+[A-Za-z_]\w*|enum\s+[A-Za-z_]\w*\s*\{[^}]*\}?)",
                    re.M)


def exports(text):
    return [" ".join(m.group(1).split()) for m in EXPORT.finditer(text)]


def build(root):
    with open(os.path.join(root, "registry.json"), encoding="utf-8") as f:
        reg = json.load(f)
    out = []
    for name, p in sorted(reg.get("packages", {}).items()):
        if p.get("removed"):
            continue
        v = p["versions"][p["latest"]]
        d = os.path.join(root, v["path"])
        with open(os.path.join(d, "lumix.json"), encoding="utf-8") as f:
            m = json.load(f)
        ex = []
        if m.get("script") and os.path.isfile(os.path.join(d, m["script"])):
            with open(os.path.join(d, m["script"]), encoding="utf-8") as f:
                ex = exports(f.read())
        out.append({"name": name, "kind": name.split("/")[0], "version": p["latest"], "description": m.get("description", ""),
                    "register": (m.get("register") or {}).get("kind"), "params": m.get("params", []),
                    "requires": m.get("requires", {}), "needs": m.get("needs", []), "exports": ex, "cost": m.get("cost"),
                    "preview": v["path"] + "/preview.png" if "preview.png" in v["files"] else None, "tag": v["tag"]})
    return {"schema": 1, "packages": out}


def dump(cat):
    return json.dumps(cat, indent=1, ensure_ascii=False) + "\n"


def selftest():
    with tempfile.TemporaryDirectory() as r:
        os.makedirs(os.path.join(r, "packages/fx/a"))
        with open(os.path.join(r, "packages/fx/a/lumix.json"), "w") as f:
            json.dump({"name": "fx/a", "version": "1.0.0", "description": "d", "script": "index.djs",
                       "params": [{"name": "n", "type": "int", "default": 1, "min": 0, "max": 9, "label": "N"}],
                       "register": {"kind": "effect"}}, f)
        with open(os.path.join(r, "packages/fx/a/index.djs"), "w") as f:
            f.write("let x = 0;\nexport const K = 3;\nexport enum E { a, b }\nexport function setup(w: int,\n  h: int) {}\n"
                    "function hidden() {}\nexport function v(): int { return 1; }\n")
        reg = {"schema": 1, "packages": {
            "fx/a": {"latest": "1.0.0", "versions": {"1.0.0": {"path": "packages/fx/a", "tag": "fx/a@1.0.0",
                                                               "files": {"index.djs": "", "lumix.json": "", "preview.png": ""}}}},
            "fx/old": {"latest": "1.0.0", "removed": True, "versions": {}}}}
        with open(os.path.join(r, "registry.json"), "w") as f:
            json.dump(reg, f)
        c = build(r)["packages"]
        assert [e["name"] for e in c] == ["fx/a"], c
        e = c[0]
        assert e["exports"] == ["const K", "enum E { a, b }", "function setup(w: int, h: int)", "function v(): int"], e["exports"]
        assert e["register"] == "effect" and e["preview"] == "packages/fx/a/preview.png" and e["params"][0]["name"] == "n"
        assert e["needs"] == [], e["needs"]
    print("selftest ok")


def main(a):
    p = os.path.join(ROOT, "catalog.json")
    if a == ["--selftest"]:
        return selftest()
    if a == ["--write"]:
        text = dump(build(ROOT))
        with open(p, "w", encoding="utf-8") as f:
            f.write(text)
        print("catalog.json: %d packages" % text.count('"tag"'))
        return
    if a == ["--check"]:
        cur = open(p, encoding="utf-8").read() if os.path.isfile(p) else ""
        if cur != dump(build(ROOT)):
            sys.exit("catalog.json is stale: run tools/catalog.py --write")
        print("catalog ok")
        return
    sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
