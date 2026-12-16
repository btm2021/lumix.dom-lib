// bg/waves 0.1.0: sea waves background: wavy horizontal bands (a long and a short sine along x, the short one
// leaning with y) made once by setup(); each frame turns the palette so the bands roll up the canvas (bg/field).
// Paints every pixel of the canvas. Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 1;
let sx: int[256];        // column terms of the field (made once)

/**
 * w, h: canvas size. pal: bg/field Pal (default 1 ocean). cell: cell size in px 2..16 (square; default 6).
 * period: ms per palette turn 500..60000, 0 = still (default 3000). amp: wave height in px 0..32 (default 6).
 * bands: palette turns from top to bottom 1..8 (default 2).
 */
export function setup(w: int, h: int, pal: int, cell: int, period: int, amp: int, bands: int) {
  P = clamp(pal, 0, 5);
  let c = clamp(cell, 2, 16);
  field_grid(w, h, c, c);
  let nx = field_cols();
  let ny = field_rows();
  let cw = field_cw();
  let ch = field_ch();
  let bh = clamp(bands, 1, 8) * 256 / max(1, h);   // field units per px of height
  let a = clamp(amp, 0, 32) * bh;                 // wave height in field units
  let x = cw / 2;
  let j = 0;
  while (j < nx) { sx[j] = int(sin(fix(x * 6)) * a * 2 / 3); x += cw; j++; }
  let i = 0;
  let y = ch / 2;
  let r = 0;
  while (r < ny) {
    let base = y * bh;
    x = cw / 2;
    j = 0;
    while (j < nx) {
      field_set(i, base + sx[j] + int(sin(fix(x * 17 + y * 9)) * a / 3));
      x += cw;
      j++;
      i++;
    }
    y += ch;
    r++;
  }
  field_speed(period);
}

/** Advances the waves by dt (ms). */
export function step(dt: time) { field_step(dt); }

/** Paints the whole canvas. */
export function paint() { field_paint(P); }
