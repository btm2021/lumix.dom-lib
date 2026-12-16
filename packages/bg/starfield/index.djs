// bg/starfield 0.1.0: stars flying out of the centre (warp). Each star has a position in front of the viewer
// (x, y in -1024..1024, depth z 16..1024); a frame brings it closer, the screen point is centre + x * focal / z, and
// a star that leaves the canvas or reaches the viewer starts again far away. Near stars are brighter and 2 x 2 px.
// Deterministic for a given seed. Black sky: a canvas is opaque, the card starts each draw() from black and the tree
// runtime keeps the last picture, so paint() blacks out where each star was drawn and draws it where it is (same
// picture on both, no clear()). Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
// Cost on the card: ~5 steps per star (48 stars: ~250 steps per frame).

const MAXN = 64;

let W = 192;
let H = 64;
let n = 48;
let v = 24;              // depth per ms, Q4
let tint = 0;
let xs: int[64];
let ys: int[64];
let zs: int[64];         // depth, Q4 (16..1024 << 4)
let px: int[64];         // screen position now (px)
let py: int[64];
let ox: int[64];         // screen position at the last frame (blacked out 2 x 2 px)
let oy: int[64];

// screen position of star i: centre + position * focal / depth
function place(i: int) {
  let z = max(16, zs[i] >> 4);
  px[i] = W / 2 + xs[i] * (W / 2) / z;
  py[i] = H / 2 + ys[i] * (W / 2) / z;
}

function respawn(i: int, far: bool) {
  xs[i] = rand(2048) - 1024;
  ys[i] = rand(2048) - 1024;
  zs[i] = far ? 1024 << 4 : (64 + rand(960)) << 4;
}

// colour by depth band b (0 far .. 2 near) and tint t: constants only (card canvas)
function fly_col(t: int, b: int): color {
  if (t == 1) { return b == 0 ? #403018 : (b == 1 ? #a08040 : #ffe0a0); }
  if (t == 2) { return b == 0 ? #182840 : (b == 1 ? #4070c0 : #b0e0ff); }
  return b == 0 ? #383838 : (b == 1 ? #989898 : #ffffff);
}

/**
 * w, h: canvas size (cv.w, cv.h). count: stars 1..64 (default 48). speed: 1..20 (default 6). tintv: 0 white,
 * 1 warm, 2 cold (default 0).
 */
export function setup(w: int, h: int, count: int, speed: int, tintv: int) {
  W = max(2, w);
  H = max(2, h);
  n = clamp(count, 1, MAXN);
  v = clamp(speed, 1, 20) * 4;
  tint = clamp(tintv, 0, 2);
  let i = 0;
  while (i < n) { respawn(i, false); place(i); ox[i] = px[i]; oy[i] = py[i]; i++; }
}

/** Brings every star closer by dt (ms, clamped to 100). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100) * v;
  let i = 0;
  while (i < n) {
    ox[i] = px[i];
    oy[i] = py[i];
    zs[i] -= d;
    if (zs[i] < 16 << 4) { respawn(i, true); }
    place(i);
    if (px[i] < 0 || px[i] >= W || py[i] < 0 || py[i] >= H) { respawn(i, true); place(i); }
    i++;
  }
}

/** Blacks out where every star was, then draws every star: far ones dim, near ones bright and 2 x 2 px. */
export function paint() {
  let i = 0;
  while (i < n) { fill(ox[i], oy[i], 2, 2, #000000); i++; }
  i = 0;
  while (i < n) {
    let z = max(16, zs[i] >> 4);
    if (z < 160) { fill(px[i], py[i], 2, 2, fly_col(tint, 2)); }
    else { pixel(px[i], py[i], fly_col(tint, z < 480 ? 1 : 0)); }
    i++;
  }
}
