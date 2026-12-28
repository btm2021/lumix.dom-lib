// bg/mosaic 0.1.0: mosaic of tiles, a half-turn gradient across plus seeded noise per tile.
// One value per cell is made once by setup(); each frame only turns the palette (bg/field), so it is cheap: about 2
// steps per cell per redraw, at most 25 redraws a second. Paints every pixel of the canvas.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 1;

/**
 * w, h: canvas size (cv.w, cv.h). pal: bg/field Pal (default 1 ocean). cell: tile size in px 4..32 (default 8). spread: random range per tile in
 * palette units 0..255 (default 64; 0 = a smooth gradient). period: ms per palette turn 500..60000, 0 = still (default 8000).
 */
export function setup(w: int, h: int, pal: int, cell: int, spread: int, period: int) {
  P = clamp(pal, 0, 5);
  let c = clamp(cell, 4, 32);
  let sp = clamp(spread, 0, 255);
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
      field_set(i, x * 128 / max(1, w) + rand(sp + 1));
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
