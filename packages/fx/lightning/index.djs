// fx/lightning 0.1.0: a zigzag bolt from the top edge (4-row segments, each moving 0..3 columns sideways) that shows bright, fades over
// 0.5 s and then rests about gap ms. Nothing is drawn while it rests; no full-screen flash. Cost on the card: ~80 steps while it shows.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Bolt colour. */
export enum Tint { white, violet, gold }

let W = 192;
let H = 64;
let tint = 0;
let gp = 4000;
let ns = 12;             // segments
let wt = 800;            // ms until the next bolt
let ag = 0;              // ms since the bolt started (>= 480: not shown)
let bx: int[17];         // x of each segment's start

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #1c0c38 : (l == 1 ? #482890 : (l == 2 ? #9068e0 : #e8d8ff)); }
  if (t == 2) { return l == 0 ? #281c04 : (l == 1 ? #684810 : (l == 2 ? #c09828 : #fff0b0)); }
  return l == 0 ? #14181c : (l == 1 ? #384860 : (l == 2 ? #8098c0 : #f0f4ff));
}

function strike() {
  let x = 16 + rand(max(1, W - 32));
  let k = 0;
  while (k <= ns) { bx[k] = x; x += rand(7) - 3; k++; }
  ag = 0;
}

/** w, h: canvas size (cv.w, cv.h). gap: ms between bolts, 1000..15000 (default 4000; the real rest is 0.5..1.5 x). tintv: Tint. rows: bolt length 16..64 (default 48). */
export function setup(w: int, h: int, gap: int, tintv: int, rows: int) {
  W = max(40, w);
  H = max(16, h);
  gp = clamp(gap, 1000, 15000);
  tint = clamp(tintv, 0, 2);
  ns = clamp(rows, 16, 64) / 4;
  ag = 480;
  wt = 800;
}

/** Ages the bolt by dt (ms, clamped to 100), or counts the rest down and strikes. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  if (ag < 480) { ag += d; if (ag >= 480) { wt = gp / 2 + rand(gp); } } else {
    wt -= d;
    if (wt <= 0) { strike(); }
  }
}

/** Draws the bolt: dim glow, then the bright path; brightness falls with age. */
export function paint() {
  if (ag >= 480) { return; }
  let l = ag < 120 ? 3 : (ag < 240 ? 2 : (ag < 360 ? 1 : 0));
  let k = 0;
  while (k < ns) {
    let a = bx[k];
    let b = bx[k + 1];
    let lo = a < b ? a : b;
    let wd = (a < b ? b - a : a - b) + 1;
    if (l >= 2) { fill(a - 1, k * 4, 3, 4, col(tint, 0)); }
    fill(a, k * 4, 1, 4, col(tint, l));
    fill(lo, k * 4 + 3, wd, 1, col(tint, l));
    k++;
  }
}
