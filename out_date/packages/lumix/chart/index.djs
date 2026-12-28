// lumix/chart 0.1.0: mini charts for a canvas: bars (coloured by rise/fall), a line, a trend arrow.
// Data: up to 32 integer points kept here (chart_push drops the oldest when full); the drawing scales them between
// their own minimum and maximum. Values may be large (gold prices): scaling uses muldiv.
// Draw functions go in draw() (the card rebuilds its drawing layer there only); colours are lumix/shape Ink names.
import { Ink, ink, Dir, arrow } from "lumix/shape";

const MAXP = 32;

let vs: int[32];
let n = 0;
let cap = 16;
let lo = 0;
let hi = 1;

/** Keeps the last points (2..32, default 16) values; clears the data. */
export function chart_setup(points: int) {
  cap = clamp(points, 2, MAXP);
  n = 0;
  lo = 0;
  hi = 1;
}

/** Appends v; when full, the oldest point goes. */
export function chart_push(v: int) {
  if (n < cap) {
    vs[n] = v;
    n++;
  } else {
    let i = 1;
    while (i < cap) { vs[i - 1] = vs[i]; i++; }
    vs[cap - 1] = v;
  }
  scale();
}

/** Sets point i (0..points-1) to v; the chart then has at least i + 1 points. */
export function chart_set(i: int, v: int) {
  if (i >= 0 && i < cap) {
    vs[i] = v;
    n = max(n, i + 1);
    scale();
  }
}

/** Number of points. */
export function chart_len(): int { return n; }

/** The newest point (0 when empty). */
export function chart_last(): int { return n > 0 ? vs[n - 1] : 0; }

/** Newest minus the one before (0 with fewer than 2 points): > 0 rise, < 0 fall. */
export function chart_delta(): int { return n > 1 ? vs[n - 1] - vs[n - 2] : 0; }

// lo, hi of the points; kept up to date by push/set (draw() may not write variables)
function scale() {
  lo = vs[0];
  hi = vs[0];
  let i = 1;
  while (i < n) {
    lo = min(lo, vs[i]);
    hi = max(hi, vs[i]);
    i++;
  }
  if (hi == lo) { hi = lo + 1; }
}

/** Smallest point (0 when empty). */
export function chart_min(): int { return n == 0 ? 0 : lo; }

/** Largest point (0 when empty). */
export function chart_max(): int {
  if (n == 0) { return 0; }
  let m = vs[0];
  let i = 1;
  while (i < n) { m = max(m, vs[i]); i++; }
  return m;
}

// row of value v in a box h px high (0 = top row, h - 1 = bottom row)
function py(v: int, h: int): int { return (h - 1) - muldiv(v - lo, h - 1, hi - lo); }

/**
 * Bars in the box (x, y, w, h), one per point, 1 px apart, as wide as fits; a bar is in up when its point is >= the
 * one before (the first one too), in down otherwise (same Ink twice: one colour). Smallest point = 1 px high.
 */
export function chart_bars(x: int, y: int, w: int, h: int, up: Ink, down: Ink) {
  if (n == 0) { return; }
  let bw = max(1, (w - (n - 1)) / n);
  let i = 0;
  while (i < n) {
    let t = py(vs[i], h);
    fill(x + i * (bw + 1), y + t, bw, h - t, i == 0 || vs[i] >= vs[i - 1] ? ink(up) : ink(down));
    i++;
  }
}

// one segment from column x0, row y0 to x1 (> x0), y1 inside the box at (x, y): a horizontal run per row when it
// is shallow, a vertical run per column when it is steep (fewest fills)
function seg(x: int, y: int, x0: int, y0: int, x1: int, y1: int, k: Ink) {
  let dx = x1 - x0;
  let ady = abs(y1 - y0);
  let bx = x + x0;
  let by = y + y0;
  let a = 0;                      // first offset of the current run
  let acc = 0;
  let i = 0;
  if (ady < dx) {                 // shallow: run j covers columns a .. dx (2j + 1) / (2 ady)
    let den = 2 * max(1, ady);
    acc = dx;
    while (i < ady) {
      let b = acc / den;
      fill(bx + a, y1 >= y0 ? by + i : by - i, b - a + 1, 1, ink(k));
      a = b + 1;
      acc += 2 * dx;
      i++;
    }
    fill(bx + a, y + y1, dx - a + 1, 1, ink(k));
  } else {                        // steep: column i covers rows a .. ady (2i + 1) / (2 dx)
    let den = 2 * dx;
    acc = ady;
    while (i < dx) {
      let b = acc / den;
      fill(bx + i, y1 >= y0 ? by + a : by - b, 1, b - a + 1, ink(k));
      a = b + 1;
      acc += 2 * ady;
      i++;
    }
    fill(x + x1, y1 >= y0 ? by + a : y + y1, 1, ady - a + 1, ink(k));
  }
}

/** Line through the points across the box (x, y, w, h), w >= 2: first point at the left edge, newest at the right. */
export function chart_line(x: int, y: int, w: int, h: int, k: Ink) {
  if (n == 0) { return; }
  if (n == 1) {
    fill(x, y + py(vs[0], h), w, 1, ink(k));
    return;
  }
  let i = 1;
  while (i < n) {
    seg(x, y, (i - 1) * (w - 1) / (n - 1), py(vs[i - 1], h), i * (w - 1) / (n - 1), py(vs[i], h), k);
    i++;
  }
}

/**
 * Trend of the newest point in an s x s box at (x, y) (s 3..32): an up arrow in up when it rose, a down arrow in
 * down when it fell, a dash in flat when equal.
 */
export function chart_trend(x: int, y: int, s: int, up: Ink, down: Ink, flat: Ink) {
  let z = clamp(s, 3, 32);
  let d = chart_delta();
  let hz = (z + 1) / 2;
  if (d > 0) {
    arrow(x + hz - 1, y + (z - hz) / 2, hz, Dir.up, up);
  } else if (d < 0) {
    arrow(x + hz - 1, y + (z - hz) / 2 + hz - 1, hz, Dir.down, down);
  } else {
    fill(x, y + z / 2 - 1, z, 2, ink(flat));
  }
}
