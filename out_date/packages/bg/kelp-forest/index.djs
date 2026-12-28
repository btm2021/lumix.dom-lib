// bg/kelp-forest 0.1.0: Ribbon kelp bending in a current below broken shafts of light.
let W = 192;
let H = 64;
let cycle = 8200;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
  return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78));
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
  let k = 0;
  while (k < 4) {
    let base = (k * 2 + 1) * W / 8;
    let i = 0;
    while (i < H / 2) {
      let drift = int(sin(fix(phase + k * 65)) * fix(i)) / 3;
      fill(base + drift + i / 3, i, max(1, 6 - i / 6), 2, shade(1));
      i += 2;
    }
    k++;
  }
  let stem = 0;
  while (stem < 15) {
    let x = (2 * stem + 1) * W / 30;
    let tall = H * (14 + stem * 29 % 24) / 64;
    let y = 0;
    while (y < tall) {
      let drift = int(sin(fix(phase + y * 6 + stem * 41)) * fix(y)) / 4;
      let width = 2 + (tall - y) * 4 / tall;
      fill(x + drift, H - y - 2, width, 3, shade(2 + stem % 3));
      y += 2;
    }
    stem++;
  }
}
