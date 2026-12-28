// lumix/clock 0.1.0: clock faces for a canvas. The time comes from sys/clock (clock(): seconds since local 00:00,
// -1 while the card has no time); clk_tick() adds the milliseconds into the second from the frame clock (edge of
// clock() + the dt of update()), so second hands sweep and flip digits animate. Faces: analog (hands and marks), 7-segment,
// retro dot-matrix (3x5 cells), flip digits. Text clocks: the scene joins clk_h() / clk_m() / clk_s() with pad().
// Card rules this follows (.dpv): drawing only from draw(); colours are arguments written as constants at the call
// in draw() (the canvas is an indexed buffer); the order in draw() is fill/pixel, then text.
import { clock } from "sys/clock";

let sec = -1;          // seconds since 00:00 shown now (-1: no time)
let prev = -1;         // the value before the last change
let tt = 0;            // ms since the first clk_tick(), summed from dt
let t_edge = 0;        // tt at the last change
let ms = 0;            // ms into the current second, 0..999 (0 until the first edge is seen)
let locked = false;    // an edge was seen: ms is real
let chg = false;
let blk = true;        // colon blink state (written only when it changes: draw() reruns when what it reads changes)

/** Reads the card clock. Call once per frame from update(dt) (1 native call, ~25 steps). */
export function clk_tick(dt: time) {
  let c = clock();
  tt = (tt + clamp(int(dt), 0, 1000)) & 0x3FFFFFFF;
  let ch = c != sec;
  if (ch != chg) { chg = ch; }
  if (ch) {
    if (sec >= 0 && c >= 0) { locked = true; }
    prev = sec;
    sec = c;
    t_edge = tt;
  }
  let m = locked && c >= 0 ? clamp((tt - t_edge) & 0x3FFFFFFF, 0, 999) : 0;
  if (m != ms) { ms = m; }
  let b = !locked || ms < 500;
  if (b != blk) { blk = b; }
}

/** The card has the time. */
export function clk_ok(): bool { return sec >= 0; }
/** The shown second changed at the last clk_tick() (rewrite texts only then). */
export function clk_changed(): bool { return chg; }
/** Seconds since 00:00 (-1 without time). */
export function clk_sec(): int { return sec; }
/** The value of clk_sec() before the last change (old digits of a flip). */
export function clk_prev(): int { return prev; }
/** Hour 0..23, minute, second (0 without time). */
export function clk_h(): int { return max(0, sec) / 3600; }
export function clk_m(): int { return max(0, sec) / 60 % 60; }
export function clk_s(): int { return max(0, sec) % 60; }
/** Milliseconds into the current second, 0..999. */
export function clk_ms(): int { return ms; }
/** Hour on a 12-hour dial (0 -> 12) and afternoon flag. */
export function clk_h12(): int { let x = clk_h() % 12; return x == 0 ? 12 : x; }
export function clk_pm(): bool { return clk_h() >= 12; }
/** Colon blink: on in the first half of each second (always on until the first edge). */
export function clk_blink(): bool { return blk; }
/** Flip phase 0..1000 over dur ms after the last change (1000 = settled). */
export function clk_flip_p(dur: int): int { return locked ? min(1000, ms * 1000 / max(1, dur)) : 1000; }
/** Digit k of seconds-of-day value v: 0 hour tens, 1 hour units, 2 minute tens, 3 minute units, 4/5 seconds. */
export function clk_digit(v: int, k: int): int {
  let x = k < 2 ? v / 3600 : k < 4 ? v / 60 % 60 : v % 60;
  return k % 2 == 0 ? x / 10 % 10 : x % 10;
}

// ---------------------------------------------------------------- drawing (call from draw())

// segments a b c d e f g of a digit as bits 0..6 (-1 or other: the dash, g only)
function segmask(d: int): int {
  switch (d) {
    case 0: return 63;
    case 1: return 6;
    case 2: return 91;
    case 3: return 79;
    case 4: return 102;
    case 5: return 109;
    case 6: return 125;
    case 7: return 7;
    case 8: return 127;
    case 9: return 111;
    default: return 64;
  }
}

// one segment rect: columns x .. x + rw, rows a .. b relative to the middle row ym (absolute row yt), clipped to a
// half (0 all, 1 top, 2 bottom) and squeezed towards the middle by k / 1000; fill in colour c
function segrect(x: int, rw: int, yt: int, a: int, b: int, half: int, k: int, c: color) {
  if (half == 2 && a < 0) { a = 0; }
  if (half == 1 && b > 0) { b = 0; }
  a = a * k / 1000;
  b = b * k / 1000;
  if (b > a) { fill(x, yt + a, rw, b - a, c); }
}

// a digit's segments in a w x h box, stroke t, hk = half * 1024 + k (k 1000 with half 0: the whole digit)
function segs(x: int, y: int, w: int, h: int, t: int, d: int, hk: int, c: color) {
  let m = segmask(d);
  let ym = h / 2;
  let g0 = ym - t / 2;
  let g1 = ym + t - t / 2;
  if (hk == 1000) {                                // whole digit: plain fills
    if ((m & 1) != 0) { fill(x, y, w, t, c); }
    if ((m & 2) != 0) { fill(x + w - t, y, t, g1, c); }
    if ((m & 4) != 0) { fill(x + w - t, y + g0, t, h - g0, c); }
    if ((m & 8) != 0) { fill(x, y + h - t, w, t, c); }
    if ((m & 16) != 0) { fill(x, y + g0, t, h - g0, c); }
    if ((m & 32) != 0) { fill(x, y, t, g1, c); }
    if ((m & 64) != 0) { fill(x, y + g0, w, t, c); }
    return;
  }
  let half = hk / 1024;
  let k = hk % 1024;
  let yt = y + ym;
  let xr = x + w - t;
  if (half != 2) {                                 // segments above the middle
    if ((m & 1) != 0) { segrect(x, w, yt, 0 - ym, t - ym, half, k, c); }
    if ((m & 2) != 0) { segrect(xr, t, yt, 0 - ym, g1 - ym, half, k, c); }
    if ((m & 32) != 0) { segrect(x, t, yt, 0 - ym, g1 - ym, half, k, c); }
  }
  if (half != 1) {                                 // segments below the middle
    if ((m & 8) != 0) { segrect(x, w, yt, h - t - ym, h - ym, half, k, c); }
  }
  if ((m & 4) != 0) { segrect(xr, t, yt, g0 - ym, h - ym, half, k, c); }
  if ((m & 16) != 0) { segrect(x, t, yt, g0 - ym, h - ym, half, k, c); }
  if ((m & 64) != 0) { segrect(x, w, yt, g0 - ym, g0 + t - ym, half, k, c); }
}

/** 7-segment digit d (0..9, other: dash) in a w x h box at x, y, stroke t px. ~40 steps. */
export function clk_seg(x: int, y: int, d: int, w: int, h: int, t: int, c: color) {
  segs(x, y, w, h, t, d, 1000, c);
}

/** Two 7-segment digits of v (00..99) with gap px between them. */
export function clk_seg2(x: int, y: int, v: int, w: int, h: int, t: int, gap: int, c: color) {
  segs(x, y, w, h, t, v / 10 % 10, 1000, c);
  segs(x + w + gap, y, w, h, t, v % 10, 1000, c);
}

/**
 * Flip digit: a card w x h in colour card, digit colour c, stroke max(1, w / 5). pair = old * 10 + new digit;
 * p = phase 0..1000 (clk_flip_p()). First half: the old top half folds down; second half: the new bottom half
 * unfolds. For any digits (countdowns, scores); clk_flip() is the clock's own.
 */
export function clk_flip_v(x: int, y: int, w: int, h: int, pair: int, p: int, c: color, card: color) {
  let od = pair / 10 % 10;
  let nw = pair % 10;
  let t = max(1, w / 5);
  fill(x, y, w, h, card);
  let ym = h / 2;
  if (p >= 1000 || od == nw) {
    segs(x, y, w, h, t, nw, 1000, c);
  } else if (p < 500) {
    segs(x, y, w, h, t, nw, 1024 + 1000, c);      // behind: new top
    segs(x, y, w, h, t, od, 2048 + 1000, c);      // old bottom
    let k = 1000 - p * 2;                         // falling flap: old top squeezed to the hinge
    fill(x, y + ym - ym * k / 1000, w, ym * k / 1000, card);
    segs(x, y, w, h, t, od, 1024 + k, c);
  } else {
    segs(x, y, w, h, t, nw, 1024 + 1000, c);
    segs(x, y, w, h, t, od, 2048 + 1000, c);      // old bottom, still standing
    let k = p * 2 - 1000;                         // flap: new bottom unfolding from the hinge over it
    fill(x, y + ym, w, (h - ym) * k / 1000, card);
    segs(x, y, w, h, t, nw, 2048 + k, c);
  }
  fill(x, y + ym, w, 1, card);                    // the hinge line
}

/** Flip digit k (clk_digit order) of the clock, flipping over dur ms after each change. */
export function clk_flip(x: int, y: int, w: int, h: int, k: int, dur: int, c: color, card: color) {
  let p = sec != prev && prev >= 0 ? clk_flip_p(dur) : 1000;
  clk_flip_v(x, y, w, h, clk_digit(max(0, prev), k) * 10 + clk_digit(max(0, sec), k), p, c, card);
}

// 3x5 glyph of a digit, bit 14 = row 0 column 0 ... bit 0 = row 4 column 2 (-1 or other: a dash)
function glyph(d: int): int {
  switch (d) {
    case 0: return 31599;
    case 1: return 11415;
    case 2: return 29671;
    case 3: return 29647;
    case 4: return 23497;
    case 5: return 31183;
    case 6: return 31215;
    case 7: return 29330;
    case 8: return 31727;
    case 9: return 31695;
    default: return 448;
  }
}

/** Retro dot-matrix digit: 3x5 cells of s px, each lit cell a (s - g) square (g = gap, 0..s-1). Size 3s x 5s. */
export function clk_dot(x: int, y: int, d: int, s: int, g: int, c: color) {
  let b = glyph(d);
  let q = max(1, s - g);
  let x1 = x + s;
  let x2 = x1 + s;
  let yy = y;
  let sh = 12;
  while (sh >= 0) {
    let r = b >> sh;
    if ((r & 4) != 0) { fill(x, yy, q, q, c); }
    if ((r & 2) != 0) { fill(x1, yy, q, q, c); }
    if ((r & 1) != 0) { fill(x2, yy, q, q, c); }
    yy += s;
    sh -= 3;
  }
}

/** Two dot-matrix digits of v (00..99), s px cells, gap g, one cell between digits. */
export function clk_dot2(x: int, y: int, v: int, s: int, g: int, c: color) {
  clk_dot(x, y, v / 10 % 10, s, g, c);
  clk_dot(x + 4 * s, y, v % 10, s, g, c);
}

/** Colon of two s x s squares, centred in height h at x, y (draw it only when clk_blink() for a blinking one). */
export function clk_colon(x: int, y: int, s: int, h: int, c: color) {
  fill(x, y + h / 3 - s / 2, s, s, c);
  fill(x, y + h * 2 / 3 - s / 2, s, s, c);
}

/** Line from x0, y0 to x1, y1 (8.8 fixed-point steps, one pixel() per point; ~12 steps per point). */
export function clk_line(x0: int, y0: int, x1: int, y1: int, c: color) {
  let n = max(abs(x1 - x0), abs(y1 - y0));
  let sx = (x1 - x0) * 256 / max(1, n);
  let sy = (y1 - y0) * 256 / max(1, n);
  let x = x0 * 256 + 128;
  let y = y0 * 256 + 128;
  while (n >= 0) {
    pixel(x >> 8, y >> 8, c);
    x += sx;
    y += sy;
    n--;
  }
}

// hand end: centre + len along angle a (degrees, 0 = 12 o'clock, clockwise)
function hx(cx: int, a: fix, n: int): int { return cx + int(sin(a) * n + 0.5); }
function hy(cy: int, a: fix, n: int): int { return cy - int(cos(a) * n - 0.5); }

/**
 * Analog dial of radius r at cx, cy: 12 marks (3, 6, 9, 12 as 2x2), hour and minute hands, a sweeping second hand
 * (secs: false hides it). Colours: marks, hands, second hand. ~600-1100 steps at r = 30 (one pixel per point).
 */
export function clk_analog(cx: int, cy: int, r: int, secs: bool, mark: color, hand: color, sc: color) {
  for (i in 0..12) {
    let a = fix(i * 30);
    let px = hx(cx, a, r);
    let py = hy(cy, a, r);
    if (i % 3 == 0) { fill(px - 1, py - 1, 2, 2, mark); } else { pixel(px, py, mark); }
  }
  let s = max(0, sec);
  let ah = fix(s % 43200 / 120) + fix(s % 120) / 120; // 360 degrees in 12 h (fix holds only +-32767)
  let am = fix(s % 3600) / 10;                       // 360 degrees in 1 h
  clk_line(cx, cy, hx(cx, ah, r / 2), hy(cy, ah, r / 2), hand);
  clk_line(cx, cy, hx(cx, am, r * 4 / 5), hy(cy, am, r * 4 / 5), hand);
  if (secs) {
    let as = fix(s % 60 * 6) + fix(ms * 6) / 1000;
    clk_line(cx, cy, hx(cx, as, r * 9 / 10), hy(cy, as, r * 9 / 10), sc);
  }
  fill(cx - 1, cy - 1, 2, 2, hand);
}
