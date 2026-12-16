// bg/plasma 0.1.0: plasma background. setup() makes the field once (a sine along x, one along y, rings around the
// centre); each frame only turns the palette (bg/field). Paints every pixel of the canvas: use it instead of
// clear(), under any overlay. Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 0;
let sx: int[256];        // column terms of the field (made once)

/**
 * w, h: canvas size (cv.w, cv.h). pal: palette, bg/field Pal (0 neon, 1 ocean, 2 fire, 3 rainbow, 4 gold, 5 sunset;
 * default 0). cell: cell width in px 2..32 (height is half of it, at least 2; default 8). period: ms per palette turn
 * 500..60000, 0 = still (default 4000). scale: size of the blobs 1..8 (default 3; larger = bigger blobs).
 */
export function setup(w: int, h: int, pal: int, cell: int, period: int, scale: int) {
  P = clamp(pal, 0, 5);
  let c = clamp(cell, 2, 32);
  field_grid(w, h, c, max(2, c / 2));
  let nx = field_cols();
  let ny = field_rows();
  let cw = field_cw();
  let ch = field_ch();
  let k = clamp(scale, 1, 8);
  let cx = w / 2;
  let cy = h / 2;
  let x = cw / 2;
  let j = 0;
  while (j < nx) { sx[j] = int((sin(fix(x * 12 / k)) + sin(fix(x * 5 / k))) * 32); x += cw; j++; }
  let i = 0;
  let y = ch / 2;
  let r = 0;
  while (r < ny) {
    let sy = int(sin(fix(y * 20 / k)) * 32) + 128;
    let dy = (y - cy) * (y - cy);
    x = cw / 2;
    j = 0;
    while (j < nx) {
      field_set(i, sx[j] + sy + int(sin(fix(((x - cx) * (x - cx) + dy) / (8 * k))) * 32));
      x += cw;
      j++;
      i++;
    }
    y += ch;
    r++;
  }
  field_speed(period);
}

/** Advances the colours by dt (ms). */
export function step(dt: time) { field_step(dt); }

/** Paints the whole canvas. */
export function paint() { field_paint(P); }
