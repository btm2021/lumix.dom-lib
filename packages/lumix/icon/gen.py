#!/usr/bin/env python3
"""Regenerates the bitmap tables of lumix/icon/index.djs from the pictures below (standard library only).

    python3 -I -B packages/lumix/icon/gen.py          # rewrites the block between the GEN markers of index.djs

'#' = colour a, '+' = colour b (accent), '.' = off. Arrows (all sizes) and the clock (12, 16) are drawn by code.
Each picture becomes horizontal runs, body runs first, then accent runs; two bytes a run: y, (x << 4 | w - 1).
Tables per size: r<N> the runs, o<N> where each icon's runs start, a<N> where its accent runs start.
"""
import math
import os

NAMES = ["sun", "cloud", "rain", "up", "down", "left", "right", "cart", "phone", "clock"]

ART = {
    8: {
        "sun": """
...++...
.+....+.
..####..
+.####.+
+.####.+
..####..
.+....+.
...++...""",
        "cloud": """
........
...##...
..####..
.######.
########
########
.######.
........""",
        "rain": """
...##...
..####..
.######.
########
.######.
........
.+.+.+..
+.+.+...""",
        "cart": """
##......
.#######
..#####.
..####..
..#.....
..#####.
..+..+..
........""",
        "phone": """
.#####..
.#...#..
.#...#..
.#...#..
.#...#..
.#####..
.##+##..
.#####..""",
        "clock": """
..####..
.#....#.
#...+..#
#...+..#
#...++.#
#......#
.#....#.
..####..""",
    },
    12: {
        "sun": """
.....++.....
.+...++...+.
..+......+..
....####....
...######...
++.######.++
++.######.++
...######...
....####....
..+......+..
.+...++...+.
.....++.....""",
        "cloud": """
............
............
.....###....
....#####...
..########..
.##########.
############
############
.##########.
............
............
............""",
        "rain": """
.....###....
....#####...
..########..
.##########.
############
############
.##########.
............
..+...+...+.
.+...+...+..
............
..+...+...+.""",
        "cart": """
###.........
..#.........
..#########.
..########..
...#######..
...######...
...#........
...########.
............
....++..++..
....++..++..
............""",
        "phone": """
...######...
...#....#...
...#....#...
...#....#...
...#....#...
...#....#...
...#....#...
...######...
...##++##...
...######...
............
............""",
    },
    16: {
        "sun": """
.......++.......
.......++.......
..+..........+..
...+........+...
......####......
.....######.....
....########....
++..########..++
++..########..++
....########....
.....######.....
......####......
...+........+...
..+..........+..
.......++.......
.......++.......""",
        "cloud": """
................
................
................
.......####.....
......######....
...##########...
..############..
.##############.
################
################
################
.##############.
................
................
................
................""",
        "rain": """
.......####.....
......######....
...##########...
..############..
.##############.
################
################
.##############.
................
..+...+...+...+.
.+...+...+...+..
................
...+...+...+....
..+...+...+.....
................
................""",
        "cart": """
###.............
..#.............
..#############.
..############..
...###########..
...##########...
....#########...
....#...........
....#...........
....###########.
................
.....++....++...
....++++..++++..
.....++....++...
................
................""",
        "phone": """
................
....########....
....#......#....
....#......#....
....#......#....
....#......#....
....#......#....
....#......#....
....#......#....
....#......#....
....#......#....
....########....
....###++###....
....########....
................
................""",
    },
}


def grid(s):
    rows = [r for r in s.strip("\n").split("\n")]
    return [list(r) for r in rows]


def arrow_up(n):
    g = [["."] * n for _ in range(n)]
    h, sw = n // 2, max(2, n // 4)
    for i in range(h):
        for x in range(n // 2 - 1 - i, n // 2 + 1 + i):
            g[i][x] = "#"
    for y in range(h, n):
        for x in range(n // 2 - sw // 2, n // 2 + sw // 2):
            g[y][x] = "#"
    return g


def clock(n):
    g = [["."] * n for _ in range(n)]
    c = (n - 1) / 2
    r = n / 2 - 0.5
    for y in range(n):
        for x in range(n):
            if abs(math.hypot(x - c, y - c) - r) < 0.55:
                g[y][x] = "#"
    m = n // 2
    for y in range(round(c - r * 0.6), m + 1):
        g[y][m] = "+"
    for x in range(m, round(c + r * 0.5) + 1):
        g[m][x] = "+"
    return g


def picture(n, name):
    if name in ("up", "down", "left", "right"):
        g = arrow_up(n)
        if name == "down":
            g = g[::-1]
        elif name in ("left", "right"):
            g = [list(r) for r in zip(*g)]
            if name == "right":
                g = [r[::-1] for r in g]
        return g
    if name in ART[n]:
        return grid(ART[n][name])
    return clock(n)


def runs(g):
    out = []
    for y, row in enumerate(g):
        x = 0
        while x < len(row):
            ch = row[x]
            if ch in "#+":
                x0 = x
                while x < len(row) and row[x] == ch:
                    x += 1
                out.append((1 if ch == "+" else 0, y, x0, x - x0))
            else:
                x += 1
    return out


def main():
    lines = []
    for n in (8, 12, 16):
        data, offs, accs = [], [0], []
        for name in NAMES:
            g = picture(n, name)
            assert len(g) == n and all(len(r) == n for r in g), (n, name)
            rs = sorted(runs(g), key=lambda r: r[0])  # body runs, then accent runs
            accs.append(offs[-1] + sum(1 for r in rs if not r[0]))
            for acc, y, x, w in rs:
                data += [y, x << 4 | (w - 1)]
            offs.append(len(data) // 2)
        lines.append(f"let r{n}: byte[] = [{', '.join(map(str, data))}];")
        lines.append(f"let o{n}: int[] = [{', '.join(map(str, offs))}];")
        lines.append(f"let a{n}: int[] = [{', '.join(map(str, accs))}];")
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "index.djs")
    with open(p, encoding="utf-8") as f:
        t = f.read()
    a, b = t.index("// GEN BEGIN"), t.index("// GEN END")
    t = t[:a] + "// GEN BEGIN (gen.py: do not edit by hand)\n" + "\n".join(lines) + "\n" + t[b:]
    with open(p, "w", encoding="utf-8") as f:
        f.write(t)


if __name__ == "__main__":
    import sys
    if "--show" in sys.argv:
        for n in (8, 12, 16):
            for name in NAMES:
                print(n, name)
                print("\n".join("".join(r) for r in picture(n, name)))
    else:
        main()
