// bg/dot-wave 0.1.0: A sheet of rounded pixels rippling vertically as a bright crest moves across it.
let W = 192;
let H = 64;
let cycle = 5600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #180c1c : (k < 2 ? #341424 : #602434)) : (k < 4 ? #943428 : (k < 5 ? #d47028 : #f8bc50)); }
  return k < 3 ? (k < 1 ? #100c30 : (k < 2 ? #241048 : #401870)) : (k < 4 ? #68349c : (k < 5 ? #b450b8 : #f8a0b0));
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
  let i = 0;
  while (i < 20) {
    let x = (2 * i + 1) * W / 40 - 2;
    let j = 0;
    while (j < 6) {
      let v = int(sin(fix(36 * i + 14 * j - phase)) * 8);
      let y = (j * 2 + 2) * H / 14 + v * H / 128 - 2;
      let col = shade((v + 8) / 4);
      fill(x + 1, y, 2, 4, col);
      fill(x, y + 1, 4, 2, col);
      j++;
    }
    i++;
  }
}
