#!/usr/bin/env python3
"""lumix/time date arithmetic against datetime, on the host VM. usage: test.py <tmp dir>"""
import datetime as dt
import os
import random
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
CR = os.path.join(os.environ.get("LUMIX_CR", os.path.join(os.path.dirname(REPO), "lumix.compiler-runtime")), "v2")
TMP = os.path.abspath(sys.argv[1])
ENV = dict(os.environ, LUMIX_PACKAGES=os.path.join(REPO, "packages"))
BASE = dt.datetime(2026, 12, 17, 8)  # fake clock of natives.h at frame time 0


def run(name, script, *args):
    os.makedirs(TMP, exist_ok=True)
    dom = os.path.join(TMP, name + ".dom")
    with open(dom, "w", encoding="utf-8") as f:
        f.write(open(os.path.join(HERE, "test.dom"), encoding="utf-8").read().split("<script>")[0]
                + '<script budget="50000">\n' + script + "\n</script>\n")
    out = os.path.join(TMP, name)
    subprocess.run([sys.executable, "-B", os.path.join(CR, "compiler", "dom2pdp.py"), dom, "-o", out, "--embed",
                    "--ext-atlas4"], env=ENV, check=True, stdout=subprocess.DEVNULL)
    r = subprocess.run([os.path.join(CR, "build", "dpv_play"), out + ".pdp", out + ".dpv", *args],
                       capture_output=True, text=True, check=True).stdout
    assert "cutoffs=0" in r, r
    return [(k, int(v)) for k, v in re.findall(r"(\w+)=(-?\d+) ", r.split("emit_first ")[1].split("\n")[0] + " ")]


def ymd(d):
    return d.year * 10000 + d.month * 100 + d.day


def sec(d):
    return d.hour * 3600 + d.minute * 60 + d.second


def pure():
    rnd = random.Random(1)
    edges = [dt.datetime(y, m, d, h, mi, s) for y, m, d, h, mi, s in [
        (2024, 1, 1, 0, 0, 0), (2024, 2, 28, 23, 59, 59), (2024, 2, 29, 12, 0, 0), (2024, 3, 1, 0, 0, 0),
        (2024, 12, 31, 23, 59, 59), (2025, 1, 1, 0, 0, 0), (2025, 2, 28, 23, 59, 59), (2025, 3, 1, 0, 0, 0),
        (2028, 2, 29, 0, 0, 1), (2096, 2, 29, 0, 0, 0), (2099, 12, 31, 23, 59, 59)]]
    span = int((dt.datetime(2100, 1, 1) - dt.datetime(2024, 1, 1)).total_seconds())
    pairs = [(a, b) for a in edges[:8] for b in edges[:8:2]] + [(a, b) for a in edges[8:] for b in edges]
    pairs += [(dt.datetime(2024, 1, 1) + dt.timedelta(seconds=rnd.randrange(span)),
               dt.datetime(2024, 1, 1) + dt.timedelta(seconds=rnd.randrange(span))) for _ in range(60)]
    total = 0
    for at in range(0, len(pairs), 40):
        lines, want = [], []
        for i, (a, b) in enumerate(pairs[at:at + 40]):
            args = f"{ymd(a)}, {sec(a)}, {ymd(b)}, {sec(b)}"
            left = int((b - a).total_seconds())
            lines += [f'emit("d", t_diff_days({args}));', f'emit("s", t_diff_secs({args}));',
                      f'emit("r", t_reached({args}) ? 1 : 0);',
                      f'emit("n", t_day_no({ymd(b)}) - t_day_no({ymd(a)}));']
            want += [("d", max(left, 0) // 86400), ("s", max(left, 0) % 86400), ("r", int(left <= 0)),
                     ("n", (b.date() - a.date()).days)]
        got = run(f"pure{at}", 'import { t_diff_days, t_diff_secs, t_reached, t_day_no } from "lumix/time";\n'
                  'import { emit } from "sys/util";\nfunction init() {\n' + "\n".join(lines) + "\n}", "--end", "0")
        assert got == want, [(i, g, w) for i, (g, w) in enumerate(zip(got, want)) if g != w][:5] or (len(got), len(want))
        total += len(want)
    hm = [0, 1, 7 * 3600 + 1800, 22 * 3600, 86399]
    lines, want = [], []
    for s in hm:
        for a in (0, 7 * 3600 + 1800, 22 * 3600):
            for b in (0, 7 * 3600 + 1800, 22 * 3600):
                lines.append(f'emit("w", t_within({s}, {a}, {b}) ? 1 : 0);')
                want.append(("w", int(a <= s < b if a < b else s >= a or s < b)))
    got = run("within", 'import { t_within } from "lumix/time";\nimport { emit } from "sys/util";\n'
              "function init() {\n" + "\n".join(lines) + "\n}", "--end", "0")
    assert got == want
    return total + len(want)


LIVE = """import { t_hour, t_hour12, t_min, t_sec, t_day, t_month, t_year, t_left_days, t_left_secs, t_done, t_until,
         t_open, t_lunar_day, t_ms } from "lumix/time";
import { emit } from "sys/util";
function update(dt: time) {
  let v = 0;
  v = t_hour(); emit("h", v);
  v = t_hour12(); emit("h12", v);
  v = t_min(); emit("mi", v);
  v = t_sec(); emit("s", v);
  v = t_day(); emit("d", v);
  v = t_month(); emit("mo", v);
  v = t_year(); emit("y", v);
  v = t_left_days(2027, 1, 1, 0, 0); emit("ld", v);
  v = t_left_secs(2027, 1, 1, 0, 0); emit("ls", v);
  v = t_done(2027, 1, 1, 0, 0) ? 1 : 0; emit("done", v);
  v = t_until(0, 0); emit("u", v);
  v = t_open(22, 0, 2, 0) ? 1 : 0; emit("open", v);
  v = t_lunar_day(); emit("am", v);
}"""


def live():
    # the script VM refuses an inlined call as a native argument: every value goes through a local
    total = 0
    # frame 0 and one frame at the moment under test: midnight, the second before, new year, a month end
    for when in (dt.datetime(2026, 12, 17, 23, 59, 59), dt.datetime(2026, 12, 18), dt.datetime(2026, 12, 31, 23, 59, 59),
                 dt.datetime(2027, 1, 1), dt.datetime(2026, 12, 31, 13, 5, 9)):
        # frames at 0, ms/4 .. ms; dpv_play counts frame time in 32 bits, so stay below 2^31 ms (24.8 days)
        ms = int((when - BASE).total_seconds()) * 1000
        got = run("live", LIVE, "--step", str(ms // 4), "--end", str(ms))
        got = got[-13:]
        left = max(int((dt.datetime(2027, 1, 1) - when).total_seconds()), 0)
        want = [("h", when.hour), ("h12", (when.hour + 11) % 12 + 1), ("mi", when.minute), ("s", when.second),
                ("d", when.day), ("mo", when.month), ("y", when.year), ("ld", left // 86400), ("ls", left % 86400),
                ("done", int(left == 0)), ("u", -sec(when) % 86400), ("open", int(when.hour >= 22 or when.hour < 2)),
                ("am", -1)]
        assert got == want, (when, got, want)
        total += len(want)
    got = run("ms", 'import { t_ms } from "lumix/time";\nimport { emit } from "sys/util";\n'
              'function update(dt: time) { let v = t_ms(int(dt)); emit("m", v); }', "--step", "250", "--end", "2250")
    assert [v for _, v in got] == [0, 0, 0, 0, 0, 250, 500, 750, 0, 250], got
    return total + len(got)


print("OK pure=%d live=%d" % (pure(), live()))
