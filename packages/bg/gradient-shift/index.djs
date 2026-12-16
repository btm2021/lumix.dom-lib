// bg/gradient-shift 2.0.0: bands of a palette drifting across the canvas. One field value per band (bg/field):
// band i holds i * 256 / bands (one palette turn across the canvas); each frame turns the palette, so the bands
// move sideways (vertical bands) or up (horizontal bands). Paints every pixel of the canvas.
// 2.0.0: runs on the card (script VM); the two free colours of 1.0.0 became a palette (card canvases draw constant
// colours only), cost ~2 steps per band + 1 per 16 px per redraw, at most 25 redraws a second.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 0;

/**
 * w, h: canvas size (cv.w, cv.h). pal: bg/field Pal (0 neon, 1 ocean, 2 fire, 3 rainbow, 4 gold, 5 sunset;
 * default 0). band: band size in px 2..32 (default 8). period: ms for one full colour cycle 1000..60000
 * (default 4000). vertical: vertical bands moving sideways (default true).
 */
export function setup(w: int, h: int, pal: int, band: int, period: int, vertical: bool) {
  P = clamp(pal, 0, 5);
  let b = clamp(band, 2, 32);
  let n = vertical ? field_grid(w, h, b, max(1, h)) : field_grid(w, h, max(1, w), b);
  let i = 0;
  while (i < n) {
    field_set(i, 256 - i * 256 / max(1, n));
    i++;
  }
  field_speed(clamp(period, 1000, 60000));
}

/** Advances the phase by dt (ms). */
export function step(dt: time) { field_step(dt); }

/** Paints every band. Covers the whole canvas. */
export function paint() { field_paint(P); }
