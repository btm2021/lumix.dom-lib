// border/dash-march 0.1.0: marching ants. A frame in glow g2, dashes in glow g crawl around it (dash and gap of equal
// length). Technique: one perimeter offset (border/ring) moved in 1/1000 px; draw() runs only when it moves a whole px.
// Draws ONLY frame pixels; a canvas is opaque (black inside): put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_len, ring_frame, ring_dashes } from "border/ring";

let W = 192;
let H = 64;
let t = 1;
let G = 0;
let G2 = 3;
let dash = 4;
let P = 512;
let spd = 12;
let pos = 0;             // 1/1000 px
let off = 0;             // whole px, read by paint()

/** w, h: canvas size (cv.w, cv.h). g, g2: border/ring Glow of the dashes and of the frame. thick: 1..4 px (default 1).
 *  dashv: dash = gap length 2..16 px (default 4). speed: px per second -60..60, negative = anticlockwise (default 12). */
export function setup(w: int, h: int, g: int, g2: int, thick: int, dashv: int, speed: int) {
  W = max(8, w);
  H = max(8, h);
  G = clamp(g, 0, 7);
  G2 = clamp(g2, 0, 7);
  t = clamp(thick, 1, 4);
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

/** Frame, then the dashes. */
export function paint() {
  ring_frame(W, H, t, G2, 3);
  ring_dashes(W, H, t, off, dash, 2 * dash, G, 7);
}
