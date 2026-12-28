// border/chase 2.0.0: bright dashes running around the edge of the canvas over a dim frame (marquee lights).
// Technique: one perimeter coordinate (border/ring) and a moving offset; the dim frame is four fills, the dashes
// are strided per edge (ring_dashes: cut at the corners, continued on the next edge). Draws ONLY the frame pixels;
// a canvas is opaque (black inside): put it under the content.
// 2.0.0: runs on the card (script VM): the colour is a glow (border/ring Glow: constant colours, which the card
// canvas needs) instead of a free colour; draw() runs only when the dashes move by a whole pixel.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_len, ring_frame, ring_dashes } from "border/ring";

let W = 192;
let H = 64;
let t = 1;               // thickness, px
let G = 0;               // glow (border/ring Glow)
let dash = 6;
let gap = 6;
let P = 512;
let off_q = 0;           // offset in 1/256 px
let off = 0;             // whole px, read by paint()
let v = 0;               // 1/256 px per ms (signed)

/**
 * Starts the chase. Call once from init().
 * w, h: canvas size in px (cv.w, cv.h). g: glow, border/ring Glow (0 gold, 1 red, 2 green, 3 blue, 4 white, 5 pink,
 * 6 cyan, 7 orange; default 0); the frame is the same glow at level 1, the dashes at 7.
 * thick: 1..4 px (default 1). dashv: dash and gap length, 2..32 px (default 6).
 * speed: -20..20 px per second / 4, > 0 clockwise (default 8 = 32 px/s).
 */
export function setup(w: int, h: int, g: int, thick: int, dashv: int, speed: int) {
  W = max(2, w);
  H = max(2, h);
  t = clamp(thick, 1, 4);
  G = clamp(g, 0, 7);
  dash = clamp(dashv, 2, 32);
  gap = dash;
  P = ring_len(W, H);
  v = clamp(speed, -20, 20) * 1024 / 1000;
}

/** Moves the dashes by dt (ms). */
export function step(dt: time) {
  off_q += v * clamp(int(dt), 0, 100);
  let pm = P << 8;
  if (off_q >= pm) { off_q -= pm; } else if (off_q < 0) { off_q += pm; }
  off = off_q >> 8;
}

/** Draws the dim frame, then every dash. Only frame pixels are written. */
export function paint() {
  ring_frame(W, H, t, G, 1);
  ring_dashes(W, H, t, off, dash, dash + gap, G, 7);
}
