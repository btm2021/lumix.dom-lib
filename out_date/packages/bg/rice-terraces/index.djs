// bg/rice-terraces 0.1.0: Layered rice terraces with narrow irrigation channels catching the evening light.
let W = 192;
let H = 64;
let cycle = 14400;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94)); }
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
  let x = 0;
  while (x < W) {
    let a = x * 360 / W;
    let row = 0;
    let top = (15 + int(sin(fix(a)) * 8)) * H / 64;
    while (row < 6) {
      let endy = row == 5 ? H : (24 + row * 8 + int(sin(fix(a + 16 * row)) * 6) + int(cos(fix(2 * a + row * 24)) * 3)) * H / 64;
      let glint = (phase + a + row * 53) % 360;
      fill(x, top, 4, endy - top, shade(1 + row % 2));
      fill(x, top, 4, 2, shade(glint < 32 ? 5 : 3));
      top = endy;
      row++;
    }
    x += 4;
  }
}
