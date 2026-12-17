// bg/stripes 0.1.0: diagonal stripes running sideways.
// One value per cell is made once by setup(); each frame only turns the palette (bg/field), so it is cheap: about 2
// steps per cell per redraw, at most 25 redraws a second. Paints every pixel of the canvas.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 5;

/**
 * w, h: canvas size (cv.w, cv.h). pal: bg/field Pal (default 5 sunset). turn: px along x for one palette turn 16..192 (default 64). slant: sideways shift
 * per 4 rows in px -16..16 (default 6; 0 = vertical stripes). period: ms per palette turn 500..60000, 0 = still (default 6000).
 */
export function setup(w: int, h: int, pal: int, turn: int, slant: int, period: int) {
  P = clamp(pal, 0, 5);
  let t = clamp(turn, 16, 192);
  let sl = clamp(slant, -16, 16);
  field_grid(w, h, 6, 4);
  let nx = field_cols();
  let ny = field_rows();
  let cw = field_cw();
  let ch = field_ch();
  let i = 0;
  let y = ch / 2;
  let r = 0;
  while (r < ny) {
    let x = cw / 2;
    let j = 0;
    while (j < nx) {
      field_set(i, 0 - (x + y * sl / 4) * 256 / t);
      x += cw;
      j++;
      i++;
    }
    y += ch;
    r++;
  }
  field_speed(period);
}

/** Advances the palette by dt (ms). */
export function step(dt: time) { field_step(dt); }

/** Paints the whole canvas. */
export function paint() { field_paint(P); }
