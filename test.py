#!/usr/bin/env python3
"""Tests of the five system libs on the card's runtime (dpv_play, host). usage: python3 -B test.py
Needs lumix.compiler-runtime beside this repo, or LUMIX_CR. Exit 1 on any failure."""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LIBS = os.path.join(HERE, "packages", "lumix")
V2 = os.path.join(os.environ.get("LUMIX_CR", os.path.join(os.path.dirname(HERE), "lumix.compiler-runtime")), "v2")
ENV = dict(os.environ, LUMIX_PACKAGES=os.path.join(HERE, "packages"))
# scene, last frame (ms), text the player must print (emit values the scene computes itself)
SCENES = [("time/test", 3000, ""), ("board/test", 3000, ""), ("interact/test", 9000, ""), ("game/test", 48000, ""),
          ("game/check", 60000, "checks=26 bad=0"), ("data/test", 1500, "fail=-5 done=65")]


def play(tmp, name, end):
    src, out = os.path.join(LIBS, name), os.path.join(tmp, name.replace("/", "-"))
    r = subprocess.run([sys.executable, "-B", os.path.join(V2, "compiler", "dom2pdp.py"), src + ".dom", "-o", out,
                        "--embed", "--ext-atlas4"], env=ENV, capture_output=True, text=True)
    if r.returncode:
        return "compile: " + (r.stdout + r.stderr)[-800:]
    ev = ["--events", src + ".ev"] if os.path.exists(src + ".ev") else []
    r = subprocess.run([os.path.join(V2, "build", "dpv_play"), out + ".pdp", out + ".dpv", "--end", str(end), *ev],
                       capture_output=True, text=True)
    return r.stdout + r.stderr


def again(o):
    """What two runs must share: everything but the host timings."""
    return re.sub(r"us_\w+=\S+|over16ms=\d+", "", o)


def main():
    subprocess.run(["make", "-s", "-C", V2, "build/dpv_play"], check=True)
    bad = 0
    with tempfile.TemporaryDirectory() as tmp:
        for name, end, want in SCENES:
            o = play(tmp, name, end)
            ok = "cutoffs=0" in o and "script_stopped" not in o and want in o and again(o) == again(play(tmp, name, end))
            steps = re.search(r"max_steps\S*=(\d+)", o)
            print("ok  " if ok else "FAIL", name, "steps", steps[1] if steps else "?")
            if not ok:
                bad += 1
                print(o[-800:])
        bad += subprocess.run([sys.executable, "-B", os.path.join(LIBS, "time", "test.py"), tmp], env=ENV).returncode != 0
    sys.exit(bad != 0)


if __name__ == "__main__":
    main()
