#!/usr/bin/env python3
"""build.py: dịch các cảnh mẫu examples/*.dom thành blob nạp card (.pdp + .dpv -> .bin), kiểm trên host nếu cần.
Chỉ thư viện chuẩn; dùng lại hàm stage/rewrite/bake/play của packages/TESTS/run.py.

    python3 -I -B examples/build.py [--out DIR] [--check] [--frames N] [cảnh ...]

1. stage: mọi gói của packages/ chép thành lab/<loại>-<tên> (lumix/* giữ tên) vào <out>/stage/packages, như run.py
   (loader của script.py chỉ nhận lumix/ và lab/); bản sao cảnh đổi import -> <out>/src/<cảnh>.dom
2. v2/compiler/dom2pdp.py (LUMIX_PACKAGES = thư mục stage) -> <out>/<cảnh>.pdp, .dpv, .json
3. firmware tools/dp/dpctl.py blob -> <out>/<cảnh>.bin (nạp card: dpctl.py scene <cảnh>.pdp <cảnh>.dpv)
--check, mỗi cảnh hai lần N khung 16 ms (mặc định 1000):
   fxplay  runtime rt2 (packages/TESTS/host/fxplay.c, như run.py; cảnh gọi sys/ đi đường .lsb, giờ giả 10:00:00
           2026-12-11): trạng thái, bước/khung avg/max, cắt ngân sách, hash 3 mốc. <particles> thành <div> rỗng ở bản này (rt2 không có hạt).
   dpv_play VM .dpv của card (firmware tests/stress/scenes/script/dpv_play.c; sys/ giả trả số native): script dừng,
           cắt, max_steps, sumhash.
Biến môi trường: LUMIX_CR (mặc định ../lumix.compiler-runtime), LUMIX_FW (mặc định ../lumix.firmware-One)."""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "packages", "TESTS"))
import run  # noqa: E402

FW = os.environ.get("LUMIX_FW", os.path.join(run.ROOT, "lumix.firmware-One"))
OUT = "/private/tmp/claude-501/s/742001123062/scratchpad/scn"


def sh(cmd, **kw):
    p = subprocess.run(cmd, capture_output=True, text=True, **kw)
    return p.returncode, (p.stdout + p.stderr).strip()


def dpv_play(out, name, frames):
    exe = os.path.join(out, "bin", "dpv_play")
    if not os.path.isfile(exe):
        rc, msg = sh(["sh", os.path.join(FW, "tests", "stress", "scenes", "script", "build_player.sh")],
                     env=dict(os.environ, OUT=os.path.dirname(exe)))
        if rc:
            sys.exit("dpv_play build failed:\n" + msg)
    b = os.path.join(out, name)
    _, txt = sh([exe, b + ".pdp", b + ".dpv", "--end", str(frames * 16)])
    kv = dict(t.split("=", 1) for t in txt.split() if "=" in t)
    stop = "stopped " + " ".join(ln for ln in txt.splitlines() if ln.startswith("script_stopped")) if "script_stopped" in txt else "ok"
    return dict(status=stop, max=kv.get("max_steps"), cut=kv.get("cutoffs"), hash=kv.get("sumhash"), us=kv.get("us_max"))


def fxplay(out, name, src_text, env, frames):
    exe = run.build_player()
    p = os.path.join(out, "fx", name + ".dom")
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        # rt2 has no particles: each becomes an empty <div> of the same id and rect (as dom2pdp's front end places it)
        f.write(re.sub(r"<particles\b([^>]*?)/>", lambda m: "<div %s></div>" % " ".join(
            re.findall(r'\b(?:id|rect)="[^"]*"', m.group(1))), src_text))
    pdom = p[:-4] + ".pdom"
    size, err = run.bake(p, pdom, env)
    if size is None:
        return dict(status="bake: " + err)
    kv, _ = run.play(exe, "pdom", pdom, frames)
    kind = "pdom"
    if kv.get("status", "").startswith("load:"):  # sys/ natives: the .lsb path (fake clock)
        n, err = run.to_lsb(p, p[:-4] + ".lsb", env)
        if n is None:
            return dict(status="lsb: " + err)
        kind = "lsb"
    runs = [run.play(exe, kind, p[:-4] + "." + kind, frames)[0] for _ in range(2)]
    hs = [sorted(v for k, v in r.items() if re.fullmatch(r"h\d+", k)) for r in runs]
    kv = runs[0]
    return dict(path=kind, status=kv.get("status"), avg=kv.get("avg"), max=kv.get("max"), cut=kv.get("cut"),
                same="yes" if hs[0] == hs[1] and hs[0] else "NO")


def main(argv):
    out = argv[argv.index("--out") + 1] if "--out" in argv else OUT
    frames = int(argv[argv.index("--frames") + 1]) if "--frames" in argv else 1000
    names = [a for a in argv if a.endswith(".dom") or (not a.startswith("-") and os.path.isfile(os.path.join(HERE, a + ".dom")))]
    names = [os.path.basename(a)[:-4] if a.endswith(".dom") else a for a in names] or sorted(
        f[:-4] for f in os.listdir(HERE) if f.endswith(".dom"))
    run.BUILD = os.path.join(out, "stage")
    pkgs = run.own_packages()
    env = dict(os.environ, LUMIX_PACKAGES=run.stage(pkgs))
    env.pop("LUMIX_ROOT", None)
    os.makedirs(os.path.join(out, "src"), exist_ok=True)
    bad = 0
    for name in names:
        with open(os.path.join(HERE, name + ".dom"), encoding="utf-8") as f:
            text = run.rewrite(f.read(), pkgs)
        src = os.path.join(out, "src", name + ".dom")
        with open(src, "w", encoding="utf-8") as f:
            f.write(text)
        base = os.path.join(out, name)
        rc, msg = sh([sys.executable, "-I", "-B", os.path.join(run.CR, "v2", "compiler", "dom2pdp.py"), src, "-o", base],
                     env=env)
        if rc:
            print(f"{name}: dom2pdp FAILED\n{msg}")
            bad += 1
            continue
        parts = [base + ".pdp"] + ([base + ".dpv"] if os.path.isfile(base + ".dpv") else [])
        rc, m2 = sh([sys.executable, "-I", os.path.join(FW, "tools", "dp", "dpctl.py"), "blob", base + ".bin"] + parts)
        if rc:
            print(f"{name}: blob FAILED: {m2}")
            bad += 1
            continue
        sizes = " ".join(f"{os.path.basename(p)} {os.path.getsize(p)} B" for p in parts + [base + ".bin"])
        print(f"{name}: {sizes}")
        for ln in msg.splitlines():
            if "warn" in ln.lower():
                print("  " + ln)
        if "--check" in argv:
            fx = fxplay(out, name, text, env, frames)
            vm = dpv_play(out, name, frames)
            vm2 = dpv_play(out, name, frames)
            vm["same"] = "yes" if vm["hash"] == vm2["hash"] else "NO"
            print(f"  fxplay   {fx}")
            print(f"  dpv_play {vm}")
            bad += fx.get("status") != "ok" or fx.get("cut") not in ("0", None) or fx.get("same") != "yes"
            bad += vm["status"] != "ok" or vm["cut"] != "0" or vm["same"] != "yes"
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
