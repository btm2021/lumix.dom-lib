// border/draw-on 0.1.0: the frame draws itself, holds, erases itself. Three phases: 0 draw (a lit arc grows from the top
// left clockwise, tip at level 7, body level 6), 1 hold (whole frame level 6), 2 erase (the lit arc shrinks from its
// start). The path is a faint frame (level 1) all the time. draw() runs only when the tip moves a whole px.
// Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_len, ring_frame, ring_dashes } from "border/ring";

let W = 192;
let H = 64;
let G = 0;
let t = 2;
let spd = 90;
let hold = 1000;
let P = 512;
let ph = 0;
let pos = 0;             // 1/1000 px
let off = 0;
let tm = 0;

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 0 gold). thick: 1..3 px (default 2). speed: px per second
 *  20..250 (default 90). hold: ms the full frame stays 200..5000 (default 1000). */
export function setup(w: int, h: int, g: int, thick: int, speed: int, holdv: int) {
  W = max(16, w);
  H = max(16, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 3);
  spd = clamp(speed, 20, 250);
  hold = clamp(holdv, 200, 5000);
  P = ring_len(W, H);
}

/** Advances the phase by dt (ms). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  if (ph == 1) {
    tm += d;
    if (tm >= hold) { ph = 2; pos = 0; off = 0; }
  } else {
    pos += spd * d;
    if (pos >= P * 1000) {
      pos = 0;
      off = 0;
      tm = 0;
      ph = ph == 0 ? 1 : 0;
    } else {
      off = pos / 1000;
    }
  }
}

/** Faint frame, then the lit arc of the current phase. */
export function paint() {
  ring_frame(W, H, t, G, 1);
  if (ph == 1) {
    ring_frame(W, H, t, G, 6);
  } else if (ph == 0) {
    if (off > 0) {
      ring_dashes(W, H, t, 0, off, P, G, 6);
      ring_dashes(W, H, t, off - min(off, 4), min(off, 4), P, G, 7);
    }
  } else {
    ring_dashes(W, H, t, off, P - off, P, G, 6);
    ring_dashes(W, H, t, off, 4, P, G, 7);
  }
}
