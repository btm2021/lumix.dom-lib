// bg/moon 0.1.0: moonlit night on black. The moon (a disc with craters and a soft two-ring glow) crosses the canvas
// left to right in a slow arc, once per period; a few stars twinkle (bright half, dim half of a 4.8 s cycle, each on its
// own phase). Position is whole pixels, so draw() runs a few times a second. Deterministic for a given seed.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXS = 24;

/** Colour family of the moon. */
export enum Tone { silver, gold, teal }

let W = 192;
let H = 64;
let R = 8;
let ns = 14;
let tone = 0;
let per = 90000;
let tm = 0;              // ms in the period
let mx = 0;              // moon centre (px)
let my = 20;
let tw = 0;              // twinkle clock, 600 ms steps
let sx: int[24];
let sy: int[24];
let hw: int[60];         // half widths at row distance d from the centre: radius R at 0, R + 3 at 20, R + 7 at 40

function mo_col(t: int): color { return t == 1 ? #f4e4b0 : (t == 2 ? #d8f0f0 : #e8ecf8); }
function mo_pit(t: int): color { return t == 1 ? #c8b080 : (t == 2 ? #a8c8c8 : #b8c0d8); }
function mo_g1(t: int): color { return t == 1 ? #3a2c12 : (t == 2 ? #10343a : #182444); }
function mo_g2(t: int): color { return t == 1 ? #20180a : (t == 2 ? #081c20 : #0c1228); }
function st_col(b: bool): color { return b ? #a0a8c0 : #303848; }

// fills table section off with the half widths of a disc of radius r
function mk(off: int, r: int) {
  let d = 0;
  while (d <= r) {
    let a = 0;
    while ((a + 1) * (a + 1) + d * d <= r * r + r) { a++; }
    hw[off + d] = a;
    d++;
  }
}

// disc of radius r centred on (x, y), one fill per row
function disc(off: int, r: int, x: int, y: int, c: color) {
  let dy = 0 - r;
  while (dy <= r) {
    let c2 = hw[off + abs(dy)];
    fill(x - c2, y + dy, c2 * 2 + 1, 1, c);
    dy++;
  }
}

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 silver, 1 gold, 2 teal; default 0). period: ms for one crossing
 * 20000..300000 (default 90000). radius: moon radius in px 4..12 (default 8). stars: 0..24 (default 14).
 */
export function setup(w: int, h: int, tonev: int, period: int, radius: int, stars: int) {
  W = max(32, w);
  H = max(24, h);
  tone = clamp(tonev, 0, 2);
  per = clamp(period, 20000, 300000);
  R = clamp(radius, 4, 12);
  ns = clamp(stars, 0, MAXS);
  mk(0, R);
  mk(20, R + 3);
  mk(40, R + 7);
  let i = 0;
  while (i < ns) { sx[i] = rand(W); sy[i] = rand(H); i++; }
  tm = per / 6;
}

/** Moves the moon along its arc and the twinkle clock by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  let span = W + 4 * R;
  mx = tm * span / per - 2 * R;
  let u = mx - W / 2;
  let hs = W / 2 + 2 * R;
  my = R + 4 + (H / 2) * (u * u) / (hs * hs);
  tw = tm / 600;
}

/** Draws the stars, the glow, the disc and its craters. */
export function paint() {
  let i = 0;
  while (i < ns) { pixel(sx[i], sy[i], st_col((tw + i * 3) % 8 < 4)); i++; }
  disc(40, R + 7, mx, my, mo_g2(tone));
  disc(20, R + 3, mx, my, mo_g1(tone));
  disc(0, R, mx, my, mo_col(tone));
  if (R >= 6) {
    fill(mx - R / 3 - 1, my - R / 3, 2, 2, mo_pit(tone));
    fill(mx + R / 4, my + R / 5, 2, 2, mo_pit(tone));
    pixel(mx - R / 5, my + R / 2, mo_pit(tone));
  }
}
