// border/comet 0.1.0: comets circling the edge: a head (level 7) and a tail of 7 arcs of level 7..1, each `tail` px long.
// Technique: border/ring ring_dashes with period = perimeter draws one arc (wrapping at the corners and at the start).
// A faint frame (level 1) is underneath. draw() runs only when the comets move a whole px. Canvas opaque.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_len, ring_frame, ring_dashes } from "border/ring";

let W = 192;
let H = 64;
let G = 6;
let t = 2;
let nc = 2;
let sl = 5;
let P = 512;
let spd = 48;
let pos = 0;             // 1/1000 px
let off = 0;

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 6 cyan). thick: 1..3 px (default 2). n: comets 1..4
 *  (default 2). tail: length of each of the 7 tail steps 2..8 px (default 5). speed: px per second -120..120, negative =
 *  anticlockwise (default 48). */
export function setup(w: int, h: int, g: int, thick: int, n: int, tail: int, speed: int) {
  W = max(8, w);
  H = max(8, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 3);
  nc = clamp(n, 1, 4);
  sl = clamp(tail, 2, 8);
  spd = clamp(speed, -120, 120);
  P = ring_len(W, H);
}

/** Moves the comets by dt (ms). */
export function step(dt: time) {
  pos += spd * clamp(int(dt), 0, 100);
  let pm = P * 1000;
  if (pos >= pm) { pos -= pm; } else if (pos < 0) { pos += pm; }
  off = pos / 1000;
}

/** Faint frame, then the 7 arcs of each comet (the tail trails the head whatever the direction). */
export function paint() {
  ring_frame(W, H, 1, G, 1);
  let k = 0;
  while (k < nc) {
    let head = off + k * P / nc;
    let j = 0;
    while (j < 7) {
      let s = spd >= 0 ? head - (j + 1) * sl : head + j * sl;
      ring_dashes(W, H, t, s, sl, P, G, 7 - j);
      j++;
    }
    k++;
  }
}
