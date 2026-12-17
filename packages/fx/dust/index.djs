// fx/dust 0.1.0: dust motes drifting slowly up and sideways, three brightness layers; every third mote sparkles on and off.
// Cost on the card: ~25 steps per mote per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Dust colours. */
export enum Tint { gold, silver, rose }

let W = 192;
let H = 64;
let n = 32;
let tint = 0;
let sp = 1;
let tm = 0;              // ms, wrapped
let xs: int[48];         // 1/256 px
let ys: int[48];
let vs: int[48];         // 1/256 px per ms, up
let zs: byte[48];

function col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #383840 : (k == 1 ? #909098 : #f0f0f8); }
  if (t == 2) { return k == 0 ? #482030 : (k == 1 ? #b0506c : #ffb0c8); }
  return k == 0 ? #403008 : (k == 1 ? #a88020 : #ffd860);
}

function mote(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (H + 1) << 8;
  zs[i] = rand(3);
  vs[i] = (1 + zs[i]) * sp;
}

/** w, h: canvas size (cv.w, cv.h). count: motes 1..48 (default 32). tintv: Tint. speedv: 1..10 drift speed (default 1). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 48);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) { mote(i, true); i++; }
}

/** Moves every mote by dt (ms, clamped to 100): up, and sideways by half its speed. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  tm = (tm + d) & 0xFFFFF;
  let wm = W << 8;
  let i = 0;
  while (i < n) {
    ys[i] -= vs[i] * d;
    xs[i] += vs[i] * d / 2;
    if (xs[i] >= wm) { xs[i] -= wm; }
    if (ys[i] < -256) { mote(i, false); }
    i++;
  }
}

/** Draws every mote; the near ones are 2x1 with a dim dot above. */
export function paint() {
  let i = 0;
  while (i < n) {
    if (i % 3 != 0 || (tm / 250 + i) % 4 != 0) {
      let x = xs[i] >> 8;
      let y = ys[i] >> 8;
      if (zs[i] == 2) {
        fill(x, y, 2, 1, col(tint, 2));
        pixel(x, y - 1, col(tint, 0));
      } else { pixel(x, y, col(tint, zs[i])); }
    }
    i++;
  }
}
