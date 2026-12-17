// border/ticks 0.1.0: ruler ticks. The top and bottom edges are 1 px lines (level 2) with ticks hanging into the canvas:
// short ones (3 px, level 4) and every `every`-th one long (6 px, level 7). Top ticks scroll right, bottom ticks left
// (a conveyor); the side edges are plain level 2 lines. draw() runs only when the scroll moves a whole px.
// Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow } from "border/ring";

let W = 192;
let H = 64;
let G = 4;
let spd = 12;
let gap = 8;
let ev = 5;
let pos = 0;             // 1/1000 px within one pattern (gap * every)
let off = 0;

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 4 white). speed: px per second -60..60, positive = top
 *  ticks to the right (default 12). gap: spacing 4..16 px (default 8). every: a long tick every N ticks 2..10 (default 5). */
export function setup(w: int, h: int, g: int, speed: int, gapv: int, every: int) {
  W = max(16, w);
  H = max(16, h);
  G = clamp(g, 0, 7);
  spd = clamp(speed, -60, 60);
  gap = clamp(gapv, 4, 16);
  ev = clamp(every, 2, 10);
}

/** Scrolls by dt (ms). */
export function step(dt: time) {
  pos += spd * clamp(int(dt), 0, 100);
  let pm = (gap * ev) * 1000;
  if (pos >= pm) { pos -= pm; } else if (pos < 0) { pos += pm; }
  off = pos / 1000;
}

/** The four lines and the ticks of the top and bottom edges. */
export function paint() {
  fill(0, 0, W, 1, glow(G, 2));
  fill(0, H - 1, W, 1, glow(G, 2));
  fill(0, 1, 1, H - 2, glow(G, 2));
  fill(W - 1, 1, 1, H - 2, glow(G, 2));
  let n0 = off / gap;
  let sh = off % gap;
  let i = 0;
  while (i * gap < W + gap) {
    let x = i * gap - gap + sh;
    if (x >= 0 && x < W) {
      let k = ((i - 1 - n0) % ev + ev) % ev;
      if (k == 0) { fill(x, 1, 1, 6, glow(G, 7)); } else { fill(x, 1, 1, 3, glow(G, 4)); }
    }
    let xb = i * gap - sh;
    if (xb >= 0 && xb < W) {
      let kb = (i + n0) % ev;
      if (kb == 0) { fill(xb, H - 7, 1, 6, glow(G, 7)); } else { fill(xb, H - 4, 1, 3, glow(G, 4)); }
    }
    i++;
  }
}
