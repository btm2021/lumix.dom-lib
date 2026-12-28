#!/usr/bin/env python3
"""build.py: dịch các cảnh mẫu examples/*.dom thành blob nạp card (.pdp + .dpv -> .bin), kiểm trên host nếu cần.
Chỉ thư viện chuẩn; dùng lại compile_scene / play / build_player của packages/TESTS/run.py.

    python3 -I -B examples/build.py [--dir DIR] [--out DIR] [--check] [--frames N] [cảnh ...]

1. CR v2/compiler/dom2pdp.py --embed, LUMIX_PACKAGES = packages/ của repo này (import tên thật, không staging)
   -> <out>/<cảnh>.pdp, .dpv, .json
2. firmware tools/dp/dpctl.py blob -> <out>/<cảnh>.bin (nạp card: dpctl.py scene <cảnh>.pdp <cảnh>.dpv)
--check: mỗi cảnh hai lần N khung 16 ms (mặc định 1000) trên CR v2/build/dpv_play (dp + VM của card trên host; sys/
   giả của CR v2/web/natives.h): script dừng, bước VM tối đa, cắt ngân sách, hash 3 mốc; lỗi khi script dừng, có cắt,
   hai lần khác nhau.
--dir: thư mục cảnh (mặc định examples/; examples/cookbook cho sổ tay kỹ thuật). Không --out: thư mục tạm mới mỗi lần chạy.
Biến môi trường: LUMIX_CR (mặc định ../lumix.compiler-runtime), LUMIX_FW (mặc định ../lumix.firmware-One)."""
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "packages", "TESTS"))
import run  # noqa: E402

FW = os.environ.get("LUMIX_FW", os.path.join(run.ROOT, "lumix.firmware-One"))


def main(argv):
    src = os.path.abspath(argv[argv.index("--dir") + 1]) if "--dir" in argv else HERE
    out = argv[argv.index("--out") + 1] if "--out" in argv else tempfile.mkdtemp(prefix="dom-lib-examples-")
    frames = int(argv[argv.index("--frames") + 1]) if "--frames" in argv else 1000
    names = [a for a in argv if a.endswith(".dom") or (not a.startswith("-") and os.path.isfile(os.path.join(src, a + ".dom")))]
    names = [os.path.basename(a)[:-4] if a.endswith(".dom") else a for a in names] or sorted(
        f[:-4] for f in os.listdir(src) if f.endswith(".dom"))
    os.makedirs(out, exist_ok=True)
    print("out:", out)
    if "--check" in argv:
        run.build_player()
    bad = 0
    for name in names:
        base = os.path.join(out, name)
        ok, msg = run.compile_scene(os.path.join(src, name + ".dom"), base, out, ("--embed",))
        if not ok:
            print(f"{name}: dom2pdp FAILED: {run.first_error(msg)}")
            bad += 1
            continue
        parts = [base + ".pdp"] + ([base + ".dpv"] if os.path.isfile(base + ".dpv") else [])
        p = subprocess.run([sys.executable, "-I", os.path.join(FW, "tools", "dp", "dpctl.py"), "blob", base + ".bin"] + parts,
                           capture_output=True, text=True)
        if p.returncode:
            print(f"{name}: blob FAILED: {(p.stdout + p.stderr).strip()}")
            bad += 1
            continue
        print(f"{name}: " + " ".join(f"{os.path.basename(x)} {os.path.getsize(x)} B" for x in parts + [base + ".bin"]))
        for ln in msg.splitlines():
            if "warn" in ln.lower():
                print("  " + ln)
        if "--check" in argv:
            marks = [100, frames // 2, frames - 1]
            r1, r2 = run.play(base, frames, marks), run.play(base, frames, marks)
            same = (r1["hashes"], r1["sum"]) == (r2["hashes"], r2["sum"]) and bool(r1["hashes"])
            print(f"  dpv_play {r1['status']} steps max {r1['max']} cutoffs {r1['cut']} hashes {'/'.join(r1['hashes'])} "
                  f"2 runs equal {'yes' if same else 'NO'}")
            bad += r1["status"] != "ok" or r1["cut"] != "0" or not same
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
