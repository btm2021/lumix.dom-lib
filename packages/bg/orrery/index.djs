// bg/orrery 0.1.0: An inclined miniature solar system with three elliptical orbits and a warm central sun.
let W = 192;
let H = 64;
let cycle = 21500;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #100c30 : (k < 2 ? #241048 : #401870)) : (k < 4 ? #68349c : (k < 5 ? #b450b8 : #f8a0b0)); }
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
  let cx = W / 2;
  let cy = H / 2;
  let n = 1;
  while (n <= 3) {
    let rx = W * n / 7;
    let ry = H * n / 8;
    let a = 0;
    while (a < 360) {
      let x = int(cos(fix(a)) * fix(rx));
      let y = int(sin(fix(a)) * fix(ry)) - x / 9;
      fill(cx + x, cy + y, 2, 1, shade(2));
      a += 4;
    }
    let v = phase * (4 - n) + n * 103;
    let px = int(cos(fix(v)) * fix(rx));
    let py = int(sin(fix(v)) * fix(ry)) - px / 9;
    fill(cx + px - n, cy + py - n - 1, 2 * n + 1, 2 * n + 3, shade(3 + n % 3));
    fill(cx + px - n - 1, cy + py - n, 2 * n + 3, 2 * n + 1, shade(4));
    fill(cx + px - n, cy + py - n, 2, 2, shade(5));
    n++;
  }
  fill(cx - 6, cy - 4, 13, 9, #ec7020);
  fill(cx - 4, cy - 6, 9, 13, #ec7020);
  fill(cx - 3, cy - 3, 7, 7, #fcc840);
}
