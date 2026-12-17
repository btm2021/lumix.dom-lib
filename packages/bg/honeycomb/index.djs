// bg/honeycomb 0.1.0: Hexagonal cells with a narrow pulse of light finding its way along the seams.
let W = 192;
let H = 64;
let cycle = 12500;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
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
  let r = 0;
  while (r < H + 10) {
    let x = ((r / 12) % 2) * 9;
    while (x < W + 9) {
      let s = abs((x + r + phase * 2 / 3) % 240 - 120);
      let col = shade(s < 10 ? 4 : (s < 24 ? 3 : 2));
      fill(x - 1, r - 4, 2, 8, col);
      let k = 0;
      while (k < 3) {
        fill(x + k * 3, r + 3 + k, 3, 2, col);
        fill(x + k * 3, r - 5 - k, 3, 2, col);
        fill(x - 3 - k * 3, r + 3 + k, 3, 2, col);
        fill(x - 3 - k * 3, r - 5 - k, 3, 2, col);
        k++;
      }
      x += 18;
    }
    r += 12;
  }
}
