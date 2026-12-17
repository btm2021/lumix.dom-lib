// bg/sunset 0.1.0: sunset over the sea. Six sky bands and three sea bands, a sun disc that sinks to the horizon and
// rises again (a triangle wave over the period), and a reflection of short bars under it that shimmer four times a
// second. Every pixel is painted. Position is quantised to 256 steps per half period, so draw() runs at most ~13
// times a second at the default period. Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Colour family. */
export enum Tone { sunset, dusk, dawn }

let W = 192;
let H = 64;
let hz = 38;             // horizon row
let R = 8;               // sun radius
let tone = 0;
let per = 40000;
let tm = 0;              // ms in the period
let sy = 10;             // sun centre row
let sh = 0;              // shimmer 0..3
let hw: int[16];         // half width of the sun at row distance d from its centre

function sky_col(t: int, k: int): color {
  if (t == 1) { return k < 3 ? (k < 1 ? #06082a : (k < 2 ? #10103c : #24184e)) : (k < 4 ? #4a2060 : (k < 5 ? #8a3478 : #d05a88)); }
  if (t == 2) { return k < 3 ? (k < 1 ? #020c1c : (k < 2 ? #041a2c : #0a3040)) : (k < 4 ? #145a58 : (k < 5 ? #28907c : #68c8a0)); }
  return k < 3 ? (k < 1 ? #0a0420 : (k < 2 ? #180830 : #34103c)) : (k < 4 ? #64184a : (k < 5 ? #a02c46 : #dc5a30));
}
function sea_col(t: int, k: int): color {
  if (t == 1) { return k < 1 ? #1c0c34 : (k < 2 ? #140824 : #0c0418); }
  if (t == 2) { return k < 1 ? #041c28 : (k < 2 ? #04141c : #020c12); }
  return k < 1 ? #2c0c30 : (k < 2 ? #1c0824 : #100418);
}
function sun_col(t: int): color { return t == 1 ? #ffb0d0 : (t == 2 ? #e8fff0 : #ffc050); }
function ref_col(t: int): color { return t == 1 ? #a04070 : (t == 2 ? #58a890 : #b84c28); }

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 sunset, 1 dusk, 2 dawn; default 0). period: ms for the sun to sink and
 * rise 8000..120000 (default 40000). radius: sun radius in px 3..12 (default 8).
 */
export function setup(w: int, h: int, tonev: int, period: int, radius: int) {
  W = max(16, w);
  H = max(16, h);
  hz = H * 3 / 5;
  tone = clamp(tonev, 0, 2);
  per = clamp(period, 8000, 120000);
  R = clamp(radius, 3, 12);
  let d = 0;
  while (d <= R) {
    let a = 0;
    while ((a + 1) * (a + 1) + d * d <= R * R + R) { a++; }
    hw[d] = a;
    d++;
  }
  sy = R + 2;
}

/** Moves the sun and the shimmer by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  let p = tm * 512 / per;
  p = p < 256 ? p : 511 - p;
  p = p - p % 2;
  sy = R + 2 + hz * p / 255;
  sh = (tm / 250) & 3;
}

/** Paints the sky, the sun (above the horizon only), the sea and the reflection. */
export function paint() {
  for (k in 0..6) {
    let y0 = k * hz / 6;
    fill(0, y0, W, (k + 1) * hz / 6 - y0, sky_col(tone, k));
  }
  let dy = 0 - R;
  while (dy <= R) {
    let y = sy + dy;
    if (y >= 0 && y < hz) {
      let c = hw[abs(dy)];
      fill(W / 2 - c, y, c * 2 + 1, 1, sun_col(tone));
    }
    dy++;
  }
  let sea = H - hz;
  for (k in 0..3) {
    let y0 = hz + k * sea / 3;
    fill(0, y0, W, hz + (k + 1) * sea / 3 - y0, sea_col(tone, k));
  }
  if (sy - R < hz) {
    let j = 0;
    while (j < 6) {
      let y = hz + 2 + j * 4;
      if (y < H) {
        let c = R * (6 - j) / 6 + (sh + j) % 3;
        fill(W / 2 - c, y, c * 2 + 1, 1, ref_col(tone));
      }
      j++;
    }
  }
}
