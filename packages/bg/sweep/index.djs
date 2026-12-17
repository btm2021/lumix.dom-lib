// bg/sweep 0.1.0: a band of light sweeping across a dim tinted field: a bright 2 px head and a four-step trail behind it
// (width px long), entering and leaving the canvas smoothly. Axis 0: rows, the band moves down; 1: columns, it moves right.
// Position is whole pixels, so draw() runs as many times a second as the band moves pixels.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Colour family. */
export enum Tone { cyan, green, amber }

/** Direction of the sweep. */
export enum Axis { down, right }

let W = 192;
let H = 64;
let tone = 0;
let per = 5000;
let wd = 16;
let ax = 0;
let tm = 0;              // ms in the sweep
let p = 0;               // head position (px, along the axis)

// level 0 = field, 1..4 trail (dim to bright), 5 head
function sw_col(t: int, l: int): color {
  if (t == 1) { return l < 3 ? (l < 1 ? #04140c : (l < 2 ? #06240e : #0a3a14)) : (l < 4 ? #105c20 : (l < 5 ? #1c9c34 : #a0ffb0)); }
  if (t == 2) { return l < 3 ? (l < 1 ? #181004 : (l < 2 ? #281a06 : #44280a)) : (l < 4 ? #70420e : (l < 5 ? #b87818 : #ffe0a0)); }
  return l < 3 ? (l < 1 ? #04121c : (l < 2 ? #06202c : #0a3444)) : (l < 4 ? #105468 : (l < 5 ? #1c88a0 : #90f0ff));
}

// one bar of the band: from a to b along the axis
function bar(a: int, b: int, c: color) {
  if (ax == 0) { fill(0, a, W, b - a, c); } else { fill(a, 0, b - a, H, c); }
}

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 cyan, 1 green, 2 amber; default 0). period: ms per sweep 1500..20000
 * (default 5000). width: trail length in px 4..32 (default 16). axisv: Axis (0 down, 1 right; default 0).
 */
export function setup(w: int, h: int, tonev: int, period: int, width: int, axisv: int) {
  W = max(8, w);
  H = max(8, h);
  tone = clamp(tonev, 0, 2);
  per = clamp(period, 1500, 20000);
  wd = clamp(width, 4, 32);
  ax = clamp(axisv, 0, 1);
}

/** Moves the band by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  let span = ax == 0 ? H : W;
  p = tm * (span + wd) / per - wd + 2;
}

/** Paints the field, the trail (farthest bar first) and the head. */
export function paint() {
  clear(sw_col(tone, 0));
  let s = wd / 4;
  for (j in 0..4) {
    bar(p - (4 - j) * s, p - (3 - j) * s, sw_col(tone, j + 1));
  }
  bar(p, p + 2, sw_col(tone, 5));
}
