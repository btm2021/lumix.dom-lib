// border/converge 0.1.0: two comets (head level 7, tail of 7 arcs) start at the middle of the top edge, run in opposite
// directions and meet at the middle of the bottom edge. Then the whole frame glows (level 7) and fades one level per
// 167 ms, and the run starts again. Technique: border/ring ring_dashes with period = perimeter draws one arc.
// draw() runs only when a comet moves a whole px or the glow changes. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_len, ring_frame, ring_dashes } from "border/ring";

let W = 192;
let H = 64;
let G = 6;
let t = 2;
let sl = 5;
let P = 512;
let spd = 70;
let half = 256;
let pos = 0;             // 1/1000 px run so far
let run = 0;             // whole px, read by paint()
let rest = false;        // true: the frame is glowing after the meeting
let gt = 0;              // ms since the meeting
let fl = 1;              // level of the frame

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 6 cyan). thick: 1..3 px (default 2). tail: length of each
 *  of the 7 tail steps 2..8 px (default 5). speed: px per second 20..120 (default 70). */
export function setup(w: int, h: int, g: int, thick: int, tail: int, speed: int) {
  W = max(16, w);
  H = max(16, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 3);
  sl = clamp(tail, 2, 8);
  spd = clamp(speed, 20, 120);
  P = ring_len(W, H);
  half = W + H;
}

/** Runs the comets, then the glow, by dt (ms). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  if (rest) {
    gt += d;
    fl = max(7 - gt / 167, 1);
    if (gt >= 1000) { rest = false; pos = 0; run = 0; fl = 1; }
  } else {
    pos += spd * d;
    if (pos >= half * 1000) { rest = true; gt = 0; fl = 7; }
    run = pos / 1000;
  }
}

// the tail of one comet: head at perimeter position h; up = the comet runs towards larger positions
function tail_at(h: int, up: bool) {
  let j = 0;
  while (j < 7) {
    ring_dashes(W, H, t, up ? h - (j + 1) * sl : h + j * sl, sl, P, G, 7 - j);
    j++;
  }
}

/** The frame (dim, or glowing after the meeting) and, during the run, both comets. */
export function paint() {
  ring_frame(W, H, t, G, fl);
  if (!rest) {
    tail_at(W / 2 + run, true);
    tail_at(W / 2 - run, false);
  }
}
