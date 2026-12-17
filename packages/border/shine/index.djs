// border/shine 0.1.0: a glint sweeps around a dim frame (level 3): four nested arcs, widths 4w 3w 2w w at levels 4 5 6 7,
// centred on a point moving clockwise. After a full lap it rests for half a lap. draw() runs only when the glint moves a
// whole px. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_len, ring_frame, ring_dashes } from "border/ring";

let W = 192;
let H = 64;
let G = 0;
let t = 2;
let wd = 6;
let P = 512;
let spd = 70;
let pos = 0;             // 1/1000 px, 0 .. 1.5 laps
let off = 0;

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 0 gold). thick: 1..3 px (default 2). width: core of the
 *  glint 3..16 px (default 6). speed: px per second 20..200 (default 70). */
export function setup(w: int, h: int, g: int, thick: int, width: int, speed: int) {
  W = max(8, w);
  H = max(8, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 3);
  wd = clamp(width, 3, 16);
  spd = clamp(speed, 20, 200);
  P = ring_len(W, H);
}

/** Moves the glint by dt (ms). */
export function step(dt: time) {
  pos += spd * clamp(int(dt), 0, 100);
  let pm = P * 1500;
  if (pos >= pm) { pos -= pm; }
  off = pos / 1000;
}

/** Dim frame, then the four arcs while the glint is on the lap. */
export function paint() {
  ring_frame(W, H, t, G, 3);
  if (off < P + 2 * wd) {
    ring_dashes(W, H, t, off - 2 * wd, 4 * wd, P, G, 4);
    ring_dashes(W, H, t, off - 3 * wd / 2, 3 * wd, P, G, 5);
    ring_dashes(W, H, t, off - wd, 2 * wd, P, G, 6);
    ring_dashes(W, H, t, off - wd / 2, wd, P, G, 7);
  }
}
