// lumix/debug 0.1.0: preview overlay for Studio and tests: frame rate and worst frame time, a pixel grid, box
// outlines, a cross. Fixed colours (magenta family) so it never looks like content.
// Keep it out of a release: put every call under a compile-time constant, const DEBUG = true / false, and set it
// false to ship. The card compiler (.dpv) then drops the overlay code; the .pdom of prepare.py still carries it
// (no dead-branch removal there today: see the report), so a release build should also drop the import.
// Steps per frame cannot be shown: no builtin reads the step counter (see the report).

let acc = 0;
let frames = 0;
let fps = 0;
let worst = 0;
let wmax = 0;

/** Counts frames; call from update() with its dt. */
export function dbg_step(dt: time) {
  let d = int(dt);
  acc += d;
  frames++;
  wmax = max(wmax, d);
  if (acc >= 1000) {
    fps = frames * 1000 / acc;
    worst = wmax;
    frames = 0;
    acc = 0;
    wmax = 0;
  }
}

/** Frames per second over the last full second. */
export function dbg_fps(): int { return fps; }

/** Longest frame (ms) of the last full second. */
export function dbg_worst(): int { return worst; }

/** Grid lines every step px (2..64) over a w x h canvas, dim magenta. Call first in draw() (it is a fill). */
export function dbg_grid(w: int, h: int, step: int) {
  let s = clamp(step, 2, 64);
  let x = 0;
  while (x < w) { fill(x, 0, 1, h, #300030); x += s; }
  let y = 0;
  while (y < h) { fill(0, y, w, 1, #300030); y += s; }
}

/** Outline of the box (x, y, w, h) in magenta. */
export function dbg_box(x: int, y: int, w: int, h: int) {
  fill(x, y, w, 1, #ff00ff);
  fill(x, y + h - 1, w, 1, #ff00ff);
  fill(x, y + 1, 1, h - 2, #ff00ff);
  fill(x + w - 1, y + 1, 1, h - 2, #ff00ff);
}

/** A 5 px cross centred on (x, y), in magenta. */
export function dbg_cross(x: int, y: int) {
  fill(x - 2, y, 5, 1, #ff00ff);
  fill(x, y - 2, 1, 5, #ff00ff);
}

/** "fps N dt M" at (x, y) on a black strip, M = worst frame ms. Text: call after every fill of the draw(). */
export function dbg_hud(x: int, y: int) {
  text(x, y, "fps " + str(fps) + " dt " + str(worst), #ff00ff);
}
