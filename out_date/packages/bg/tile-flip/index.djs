// bg/tile-flip 0.1.0: Alternating rows of square shutters turn on edge before revealing their other face.
let W = 192;
let H = 64;
let cycle = 9400;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #100c30 : (k < 2 ? #241048 : #401870)) : (k < 4 ? #68349c : (k < 5 ? #b450b8 : #f8a0b0)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
  return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94));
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
  while (r < H) {
    let x = 0;
    while (x < W) {
      let a = (phase + muldiv(r, 17, 8) + muldiv(x, 9, 8)) % 360;
      let side = a < 180 ? 1 : 3;
      let thick = min(7, 1 + abs((a % 180) - 90) / 8);
      let inset = (8 - thick) / 2;
      if ((r & 8) == 0) { fill(x + inset, r, thick, 7, shade(side)); }
      else { fill(x, r + inset, 7, thick, shade(side)); }
      x += 8;
    }
    r += 8;
  }
}
