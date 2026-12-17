// bg/aurora 0.1.0: vertical curtains of colour, leaning and drifting slowly like an aurora.
// One value per cell is made once by setup(); each frame only turns the palette (bg/field), so it is cheap: about 2
// steps per cell per redraw, at most 25 redraws a second. Paints every pixel of the canvas.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { field_grid, field_cols, field_rows, field_cw, field_ch, field_set, field_speed, field_step, field_paint } from "bg/field";

let P = 0;

/**
 * w, h: canvas size (cv.w, cv.h). pal: bg/field Pal (default 0 neon). width: px of the main curtain 24..192 (default 64). sway: lean of the
 * curtains, degrees per row 0..20 (default 6). period: ms per palette turn 500..60000, 0 = still (default 12000).
 */
export function setup(w: int, h: int, pal: int, width: int, sway: int, period: int) {
  P = clamp(pal, 0, 5);
  let wd = clamp(width, 24, 192);
  let sw = clamp(sway, 0, 20);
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
      field_set(i, int(sin(fix(x * 360 / wd)) * 90) + int(sin(fix(x * 360 / (wd / 2 + 5) + y * sw)) * 25));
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
