// border/double-line 0.1.0: two nested 1 px frames, the outer one's dashes run clockwise, the inner one's anticlockwise.
// Each frame is dim (level 1) with bright dashes (level 7) of equal dash and gap. Draws ONLY frame pixels; a canvas is
// opaque (black inside): put it under the content. draw() runs only when the dashes move a whole px.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow, ring_len } from "border/ring";

/** One frame line of thickness t, inset d px, glow g at level l: four fills. */
function frame_at(d: int, t: int, g: int, l: int) {
  let w = W - 2 * d;
  let h = H - 2 * d;
  fill(d, d, w, t, glow(g, l));
  fill(d, d + h - t, w, t, glow(g, l));
  fill(d, d + t, t, h - 2 * t, glow(g, l));
  fill(d + w - t, d + t, t, h - 2 * t, glow(g, l));
}

// first dash start on an edge that begins at perimeter position s: in -period..0
function first(o: int, s: int, period: int): int {
  let r = (o - s) % period;
  if (r < 0) { r += period; }
  return r - period;
}

/** Like border/ring ring_dashes, for the frame inset d px (perimeter of the inset frame): dashes of `dl` px every
 *  `period` px, the first at position o (any integer), t px thick. */
function dashes_at(d: int, t: int, o: int, dl: int, period: int, g: int, l: int) {
  let w = W - 2 * d;
  let h = H - 2 * d;
  let s = first(o, 0, period);
  while (s < w) {
    let a = max(s, 0);
    let b = min(s + dl, w);
    if (b > a) { fill(d + a, d, b - a, t, glow(g, l)); }
    s += period;
  }
  s = first(o, w, period);
  while (s < h) {
    let a = max(s, 0);
    let b = min(s + dl, h);
    if (b > a) { fill(d + w - t, d + a, t, b - a, glow(g, l)); }
    s += period;
  }
  s = first(o, w + h, period);
  while (s < w) {
    let a = max(s, 0);
    let b = min(s + dl, w);
    if (b > a) { fill(d + w - b, d + h - t, b - a, t, glow(g, l)); }
    s += period;
  }
  s = first(o, 2 * w + h, period);
  while (s < h) {
    let a = max(s, 0);
    let b = min(s + dl, h);
    if (b > a) { fill(d, d + h - b, t, b - a, glow(g, l)); }
    s += period;
  }
}

let W = 192;
let H = 64;
let G = 0;
let G2 = 6;
let dash = 6;
let P = 512;
let spd = 14;
let pos = 0;             // 1/1000 px
let off = 0;

/** w, h: canvas size (cv.w, cv.h). g, g2: border/ring Glow of the outer and the inner frame. dashv: dash = gap length
 *  2..16 px (default 6). speed: px per second -60..60 of the outer dashes, the inner ones go the other way (default 14). */
export function setup(w: int, h: int, g: int, g2: int, dashv: int, speed: int) {
  W = max(12, w);
  H = max(12, h);
  G = clamp(g, 0, 7);
  G2 = clamp(g2, 0, 7);
  dash = clamp(dashv, 2, 16);
  spd = clamp(speed, -60, 60);
  P = ring_len(W, H);
}

/** Moves the dashes by dt (ms). */
export function step(dt: time) {
  pos += spd * clamp(int(dt), 0, 100);
  let pm = P * 1000;
  if (pos >= pm) { pos -= pm; } else if (pos < 0) { pos += pm; }
  off = pos / 1000;
}

/** Both frames and their dashes. */
export function paint() {
  frame_at(0, 1, G, 1);
  dashes_at(0, 1, off, dash, 2 * dash, G, 7);
  frame_at(2, 1, G2, 1);
  dashes_at(2, 1, -off, dash, 2 * dash, G2, 7);
}
