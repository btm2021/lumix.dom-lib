// bg/matrix 0.1.0: "digital rain": columns of glyphs; a bright head runs down each column and lights the glyphs
// behind it, which fade over a short trail. Glyphs are fixed per cell (a hash of column and row) like the film, so
// only the light moves. Column speeds and starts are seeded (deterministic for a given seed).
// Black background: a canvas is opaque, the card starts each draw() from black and the tree runtime keeps the last
// picture, so paint() blacks out the rows each trail left since the last frame (one fill per column) instead of a
// clear(). Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
// Card: text() layers come from a pool sized at compile time (16 columns x 4 glyphs = 64; the display processor binds
// at most 256 value slots per scene, 24 x 4 glyphs needed 288).

const MAXC = 16;
const TRAIL = 4;
const GH = 8;            // row height, px (5x7 font)

let GL: str(32) = "0123456789ABCDEFXZ$#+=*<>";
let NG = 25;
let W = 192;
let H = 64;
let nc = 16;
let dx = 12;             // column pitch, px
let rows = 8;
let tone = 0;
let hd: int[16];         // head row, Q8 (may start above the canvas)
let sp: int[16];         // rows per ms, Q8
let ot: int[16];         // tail row (last lit row) at the last frame

/** Glyph colour of trail position k (0 = head) in tone t: green, gold, blue. */
function mx_col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #fff0c0 : (k == 1 ? #ffc020 : (k == 2 ? #a07000 : #403000)); }
  if (t == 2) { return k == 0 ? #e0f0ff : (k == 1 ? #40a0ff : (k == 2 ? #2050a0 : #102040)); }
  return k == 0 ? #d0ffd0 : (k == 1 ? #20ff40 : (k == 2 ? #10a020 : #004010));
}

/**
 * w, h: canvas size (cv.w, cv.h). cols: columns 1..16 (default 16, spread over the width). speed: 1..10 (default 4).
 * tonev: 0 green, 1 gold, 2 blue (default 0).
 */
export function setup(w: int, h: int, cols: int, speed: int, tonev: int) {
  W = max(8, w);
  H = max(8, h);
  nc = clamp(cols, 1, MAXC);
  dx = max(6, W / nc);
  rows = (H + GH - 1) / GH;
  tone = clamp(tonev, 0, 2);
  NG = len(GL);
  let s = clamp(speed, 1, 10);
  let i = 0;
  while (i < nc) {
    hd[i] = (0 - rand(rows * 2)) << 8;
    sp[i] = s * (2 + rand(4));
    ot[i] = (hd[i] >> 8) - TRAIL + 1;
    i++;
  }
}

/** Moves every head down by dt (ms); a head that left the canvas (trail included) starts again above it. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < nc) {
    ot[i] = (hd[i] >> 8) - TRAIL + 1;
    hd[i] += sp[i] * d;
    if ((hd[i] >> 8) - TRAIL >= rows) { hd[i] = (0 - rand(rows)) << 8; }
    i++;
  }
}

/** Blacks out the rows each trail left, then draws the lit glyphs of every column. */
export function paint() {
  let i = 0;
  while (i < nc) {
    let t = (hd[i] >> 8) - TRAIL + 1;
    let a = max(0, ot[i]);
    let b = t > ot[i] ? min(t, rows) : rows;   // a restarted column: black out the rest of the old trail
    if (b > a) { fill(i * dx, a * GH, dx, (b - a) * GH, #000000); }
    i++;
  }
  for (c in 0..16) {
    if (c < nc) {
      let r0 = hd[c] >> 8;
      for (k in 0..4) {
        let r = r0 - k;
        if (r >= 0 && r < rows) {
          text(c * dx + (dx - 5) / 2, r * GH, sub(GL, (c * 7 + r * 13 + c * r) % NG, 1), mx_col(tone, k));
        }
      }
    }
  }
}
