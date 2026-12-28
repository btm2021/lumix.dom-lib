// bg/fire 0.1.0: fire background: flame tongues rising. setup() makes the field once: height (two palette turns
// from top to bottom) plus smooth sideways noise (sines) plus a little seeded randomness; each frame turns the fire
// palette (dark gaps between the tongues) so the tongues climb (bg/field). Paints every pixel of the canvas.
// Deterministic for a given seed. Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 2;
let sx: int[256];        // column terms of the field (made once)

/**
 * w, h: canvas size. pal: bg/field Pal (default 2 fire; 4 gold and 5 sunset also look like flames). cell: cell height
 * in px 2..16 (width 2 x; default 4: 8 x 4 px). period: ms per palette turn 500..60000 (default 1500; smaller = faster).
 * rough: randomness 0..64 (default 24).
 */
export function setup(w: int, h: int, pal: int, cell: int, period: int, rough: int) {
  P = clamp(pal, 0, 5);
  let c = clamp(cell, 2, 16);
  field_grid(w, h, c * 2, c);
  let nx = field_cols();
  let ny = field_rows();
  let cw = field_cw();
  let ch = field_ch();
  let hb = 512 / max(1, h);
  let rr = clamp(rough, 0, 64);
  let x = cw / 2;
  let j = 0;
  while (j < nx) { sx[j] = int(sin(fix(x * 9)) * 40); x += cw; j++; }
  let i = 0;
  let y = ch / 2;
  let r = 0;
  while (r < ny) {
    x = cw / 2;
    j = 0;
    while (j < nx) {
      field_set(i, y * hb + sx[j] + int(sin(fix(x * 23 + y * 5)) * 24) + (rr > 0 ? rand(rr) : 0));
      x += cw;
      j++;
      i++;
    }
    y += ch;
    r++;
  }
  field_speed(period);
}

/** Advances the flames by dt (ms). */
export function step(dt: time) { field_step(dt); }

/** Paints the whole canvas. */
export function paint() { field_paint(P); }
