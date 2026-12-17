// bg/plaid 0.1.0: woven plaid: a triangle wave along x plus one along y.
// One value per cell is made once by setup(); each frame only turns the palette (bg/field), so it is cheap: about 2
// steps per cell per redraw, at most 25 redraws a second. Paints every pixel of the canvas.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 0;

/**
 * w, h: canvas size (cv.w, cv.h). pal: bg/field Pal (default 0 neon). turn: px of one weave 8..96 (default 32). cell: field cell size in px 2..8
 * (default 6; cells are made larger when there would be more than 768). period: ms per palette turn 500..60000, 0 = still (default 7000).
 */
export function setup(w: int, h: int, pal: int, turn: int, cell: int, period: int) {
  P = clamp(pal, 0, 5);
  let t = clamp(turn, 8, 96);
  let c = clamp(cell, 2, 8);
  field_grid(w, h, c, c);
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
      field_set(i, abs(((x * 256 / t) & 255) - 128) + abs(((y * 256 / t) & 255) - 128));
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
