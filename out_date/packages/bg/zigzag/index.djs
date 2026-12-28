// bg/zigzag 0.1.0: An offset herringbone fabric with three coloured bands travelling sideways.
let W = 192;
let H = 64;
let cycle = 5600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94)); }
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
  let x = 0;
  while (x < W) {
    let tooth = abs(((x + phase * 48 / 360) % 48) - 24) / 2;
    let y = tooth - 24;
    while (y < H) {
      fill(x, y, 2, 6, shade(2));
      fill(x, y + 6, 2, 6, shade(1));
      fill(x, y + 14, 2, 3, shade(3));
      y += 24;
    }
    x += 2;
  }
}
