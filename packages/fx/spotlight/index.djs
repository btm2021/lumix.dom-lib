// fx/spotlight 0.1.0: a round light made of three nested discs (dim, mid, bright; rows in pairs) gliding left and right on a sine
// path with a small bob. Disc widths are tabulated once in setup(). Cost on the card: ~250 steps per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Light colour. */
export enum Tint { white, warm, cyan }

let W = 192;
let H = 64;
let R = 14;
let tint = 0;
let sp = 3;
let ph: fix = 0.0;       // path phase, degrees
let pb: fix = 0.0;       // bob phase
let cx = 96;
let cy = 32;
let h0: int[32];         // half widths of the three discs for row pair j (dy = 2j - R)
let h1: int[32];
let h2: int[32];

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #281c08 : (l == 1 ? #785820 : #ffe0a0); }
  if (t == 2) { return l == 0 ? #082028 : (l == 1 ? #206878 : #b0f0ff); }
  return l == 0 ? #202028 : (l == 1 ? #606068 : #e8e8f0);
}

// half width of a disc of radius r at row offset dy, -1 when the row is outside
function hw(r: int, dy: int): int {
  if (dy * dy > r * r) { return -1; }
  let x = 0;
  while ((x + 1) * (x + 1) + dy * dy <= r * r) { x++; }
  return x;
}

/** w, h: canvas size (cv.w, cv.h). radius: outer radius 6..30 px (default 14). tintv: Tint. speedv: 1..10 (default 3). */
export function setup(w: int, h: int, radius: int, tintv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  R = clamp(radius, 6, 30);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  let j = 0;
  while (j <= R) {
    let dy = 2 * j - R;
    h0[j] = hw(R, dy);
    h1[j] = hw(R * 2 / 3, dy);
    h2[j] = hw(R / 3, dy);
    j++;
  }
  cx = W / 2;
  cy = H / 2;
}

/** Moves the light by dt (ms, clamped to 100). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  ph += fix(sp * d) / 40;
  pb += fix(sp * d) / 25;
  if (ph >= 360.0) { ph -= 360.0; }
  if (pb >= 360.0) { pb -= 360.0; }
  cx = W / 2 + int(sin(ph) * (W / 2 - 4));
  cy = H / 2 + int(sin(pb) * (H / 6));
}

/** Draws the three discs, two rows at a time. */
export function paint() {
  let j = 0;
  while (j <= R) {
    let y = cy - R + 2 * j;
    if (h0[j] >= 0) { fill(cx - h0[j], y, 2 * h0[j] + 1, 2, col(tint, 0)); }
    if (h1[j] >= 0) { fill(cx - h1[j], y, 2 * h1[j] + 1, 2, col(tint, 1)); }
    if (h2[j] >= 0) { fill(cx - h2[j], y, 2 * h2[j] + 1, 2, col(tint, 2)); }
    j++;
  }
}
