// bg/ripple 0.1.0: rings spreading from the centre (water ripple).
// One value per cell is made once by setup(); each frame only turns the palette (bg/field), so it is cheap: about 2
// steps per cell per redraw, at most 25 redraws a second. Paints every pixel of the canvas.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 1;

/**
 * w, h: canvas size (cv.w, cv.h). pal: bg/field Pal (default 1 ocean). gap: px from ring to ring 8..96 (default 24). shape: 0 diamond,
 * 1 square (default 0). period: ms per palette turn 500..60000, 0 = still (default 5000).
 */
export function setup(w: int, h: int, pal: int, gap: int, shape: int, period: int) {
  P = clamp(pal, 0, 5);
  let g = clamp(gap, 8, 96);
  let cx = w / 2;
  let cy = h / 2;
  let sq = shape == 1;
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
      field_set(i, 0 - (sq ? max(abs(x - cx), abs(y - cy)) : abs(x - cx) + abs(y - cy)) * 256 / g);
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
