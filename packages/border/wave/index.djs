// border/wave 0.1.0: a brightness wave travelling around the edge. The frame is cut into 8 px cells along the
// perimeter; cell p has level 1 + 6 x triangle((p - offset) mod wavelength). The wavelength is rounded so a whole number of
// waves fits the perimeter (no seam). draw() runs only when the offset moves 4 px. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow, ring_len } from "border/ring";

const SEG = 8;

let W = 192;
let H = 64;
let G = 6;
let t = 2;
let wl = 96;
let P = 512;
let spd = 30;
let pos = 0;             // 1/1000 px
let off = 0;             // multiple of 4 px

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 6 cyan). thick: 1..4 px (default 2). wlen: wavelength
 *  32..256 px (default 96). speed: px per second -80..80, negative = anticlockwise (default 30). */
export function setup(w: int, h: int, g: int, thick: int, wlen: int, speed: int) {
  W = max(16, w);
  H = max(16, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 4);
  spd = clamp(speed, -80, 80);
  P = ring_len(W, H);
  wl = P / max(1, (P + clamp(wlen, 32, 256) / 2) / clamp(wlen, 32, 256));
}

/** Moves the wave by dt (ms). */
export function step(dt: time) {
  pos += spd * clamp(int(dt), 0, 100);
  let pm = P * 1000;
  if (pos >= pm) { pos -= pm; } else if (pos < 0) { pos += pm; }
  off = pos / 1000;
  off = off / 4 * 4;
}

// level of the cell at perimeter position p
function lev(p: int): int {
  let q = (p - off) % wl;
  if (q < 0) { q += wl; }
  let r = q * 14 / wl;
  return max(r <= 7 ? r : 14 - r, 1);
}

/** Every 8 px cell of the frame, top, right, bottom, left, at its level. */
export function paint() {
  let s = 0;
  while (s < W) { let a = min(SEG, W - s); fill(s, 0, a, t, glow(G, lev(s))); s += SEG; }
  s = 0;
  while (s < H) { let a = min(SEG, H - s); fill(W - t, s, t, a, glow(G, lev(W + s))); s += SEG; }
  s = 0;
  while (s < W) { let a = min(SEG, W - s); fill(W - s - a, H - t, a, t, glow(G, lev(W + H + s))); s += SEG; }
  s = 0;
  while (s < H) { let a = min(SEG, H - s); fill(0, H - s - a, t, a, glow(G, lev(2 * W + H + s))); s += SEG; }
}
