// bg/tape-reels 0.1.0: A pair of spinning magnetic tape reels joined by a moving strip of tape.
let W = 192;
let H = 64;
let cycle = 9400;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #180c1c : (k < 2 ? #341424 : #602434)) : (k < 4 ? #943428 : (k < 5 ? #d47028 : #f8bc50)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8)); }
  return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878));
}

/** Initialise the opaque layer from the canvas size and its Studio controls. */
export function setup(w: int, h: int, tone: int, period: int) {
  W = max(1, w);
  H = max(1, h);
  ink = clamp(tone, 0, 2);
  cycle = clamp(period, 3600, 24000);
  elapsed = 0;
  phase = 0;
}

/** Quantise time to 40 ms so an unchanged phase need not redraw. */
export function step(dt: time) {
  elapsed = (elapsed + clamp(int(dt), 0, 100)) % cycle;
  phase = muldiv(elapsed / 40, 14400, cycle);
}

/** Called from the canvas draw() only. */
export function paint() {
  let cy = H / 2 - 2;
  let r = min(H / 3, W / 6);
  fill(r + 6, cy + r + 4, W - 2 * (r + 6), 2, shade(3));
  let i = 0;
  while (i < 2) {
    let cx = i == 0 ? r + 6 : W - r - 6;
    let base = i == 0 ? phase : phase * 2;
    let a = 0;
    while (a < 360) {
      let x = int(cos(fix(a)) * fix(r));
      let y = int(sin(fix(a)) * fix(r));
      fill(cx + x - 1, cy + y - 1, 3, 3, shade(3));
      fill(cx + x * 4 / 5 - 1, cy + y * 4 / 5 - 1, 3, 3, shade(2));
      a += 6;
    }
    let k = 0;
    while (k < 6) {
      let ang = k * 60 + base;
      let x = int(cos(fix(ang)) * fix(r));
      let y = int(sin(fix(ang)) * fix(r));
      fill(cx + x / 2 - 3, cy + y / 2 - 3, 7, 7, shade(2));
      fill(cx + x / 2 - 1, cy + y / 2 - 1, 3, 3, shade(4));
      k++;
    }
    fill(cx - 3, cy - 3, 7, 7, shade(5));
    fill(cx - 1, cy - 1, 3, 3, shade(0));
    fill(cx - 3, cy + r + 2, 7, 6, shade(4));
    i++;
  }
  let t = phase * 32 / 360;
  while (t < W) {
    if (t > r + 10 && t < W - r - 12) { fill(t, cy + r + 4, 4, 2, shade(5)); }
    t += 32;
  }
}
