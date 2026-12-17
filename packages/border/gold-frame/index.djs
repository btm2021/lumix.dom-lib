// border/gold-frame 0.1.0: an outer 1 px line (level 5) and an inner one (level 3) 2 px apart, optional studs in the four
// corners (5 x 5 level 7 with a dark 3 x 3 centre) and a glint (arcs of 24, 12 px at levels 6, 7) running along the outer
// line. draw() runs only when the glint moves a whole px (never, with speed 0). Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow, ring_len, ring_dashes } from "border/ring";

/** One frame line of thickness t, inset d px, glow g at level l: four fills. */
function frame_at(d: int, t: int, g: int, l: int) {
  let w = W - 2 * d;
  let h = H - 2 * d;
  fill(d, d, w, t, glow(g, l));
  fill(d, d + h - t, w, t, glow(g, l));
  fill(d, d + t, t, h - 2 * t, glow(g, l));
  fill(d + w - t, d + t, t, h - 2 * t, glow(g, l));
}

let W = 192;
let H = 64;
let G = 0;
let spd = 40;
let studs = true;
let P = 512;
let pos = 0;             // 1/1000 px
let off = 0;

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 0 gold). speed: glint px per second 0..120 (default 40,
 *  0 = no glint). studs: corner studs (default true). */
export function setup(w: int, h: int, g: int, speed: int, studsv: bool) {
  W = max(16, w);
  H = max(16, h);
  G = clamp(g, 0, 7);
  spd = clamp(speed, 0, 120);
  studs = studsv;
  P = ring_len(W, H);
}

/** Moves the glint by dt (ms). */
export function step(dt: time) {
  pos += spd * clamp(int(dt), 0, 100);
  let pm = P * 1000;
  if (pos >= pm) { pos -= pm; } else if (pos < 0) { pos += pm; }
  off = pos / 1000;
}

/** Two lines, studs, glint. */
export function paint() {
  frame_at(0, 1, G, 5);
  frame_at(3, 1, G, 3);
  if (studs) {
    fill(0, 0, 5, 5, glow(G, 7));
    fill(W - 5, 0, 5, 5, glow(G, 7));
    fill(0, H - 5, 5, 5, glow(G, 7));
    fill(W - 5, H - 5, 5, 5, glow(G, 7));
    fill(1, 1, 3, 3, glow(G, 2));
    fill(W - 4, 1, 3, 3, glow(G, 2));
    fill(1, H - 4, 3, 3, glow(G, 2));
    fill(W - 4, H - 4, 3, 3, glow(G, 2));
  }
  if (spd > 0) {
    ring_dashes(W, H, 1, off - 12, 24, P, G, 6);
    ring_dashes(W, H, 1, off - 6, 12, P, G, 7);
  }
}
