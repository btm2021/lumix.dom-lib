// bg/grid 0.1.0: a thin grid on black: dim lines every gap px, a brighter dot at each crossing. The whole grid drifts
// diagonally (horizontal lines at one speed, vertical lines at half). Position is in 1/256 px and wraps by one cell,
// so draw() runs only when a line moves a whole pixel.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Colour family. */
export enum Tone { cyan, magenta, green }

let W = 192;
let H = 64;
let gap = 16;
let sp = 3;
let tone = 0;
let a = 0;               // drift, 1/256 px of the horizontal lines, 0 .. 2 gap - 1 cells
let gx = 0;              // vertical lines offset (px)
let gy = 0;              // horizontal lines offset (px)

function gr_line(t: int): color { return t == 1 ? #3c0c3c : (t == 2 ? #0c3c1c : #083440); }
function gr_node(t: int): color { return t == 1 ? #c040c8 : (t == 2 ? #30c860 : #28b0c8); }

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 cyan, 1 magenta, 2 green; default 0). gapv: cell size in px 8..32
 * (default 16). speed: -10..10, drift (default 3, about 8 px a second; negative reverses, 0 = still).
 */
export function setup(w: int, h: int, tonev: int, gapv: int, speed: int) {
  W = max(8, w);
  H = max(8, h);
  tone = clamp(tonev, 0, 2);
  gap = clamp(gapv, 8, 32);
  sp = clamp(speed, -10, 10);
}

/** Drifts the grid by dt (ms). */
export function step(dt: time) {
  let m = gap << 9;
  a = ((a + sp * clamp(int(dt), 0, 100) * 2 / 3) % m + m) % m;
  gx = (a >> 9) % gap;
  gy = (a >> 8) % gap;
}

/** Draws the lines, then the crossings. */
export function paint() {
  let x = gx;
  while (x < W) { fill(x, 0, 1, H, gr_line(tone)); x += gap; }
  let y = gy;
  while (y < H) {
    fill(0, y, W, 1, gr_line(tone));
    x = gx;
    while (x < W) { pixel(x, y, gr_node(tone)); x += gap; }
    y += gap;
  }
}
