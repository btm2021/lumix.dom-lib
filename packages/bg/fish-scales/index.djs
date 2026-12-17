// bg/fish-scales 0.1.0: Overlapping scales with crescent edges catching a travelling highlight.
let W = 192;
let H = 64;
let cycle = 13500;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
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
  while (r < H + 8) {
    let c = 0;
    let dx = ((r / 10) % 2) * 12;
    while (c < W + 12) {
      let x = c - dx;
      let gleam = (phase + c + r * 3) % 360;
      let col = shade(gleam < 28 ? 4 : 2);
      fill(x - 5, r + 5, 11, 2, col);
      fill(x - 8, r + 3, 4, 2, col);
      fill(x + 5, r + 3, 4, 2, col);
      fill(x - 10, r, 3, 3, col);
      fill(x + 8, r, 3, 3, col);
      fill(x - 12, r - 4, 3, 4, col);
      fill(x + 10, r - 4, 3, 4, col);
      fill(x - 3, r + 1, 7, 2, shade(3));
      fill(x - 5, r - 2, 3, 3, shade(3));
      fill(x + 3, r - 2, 3, 3, shade(3));
      c += 24;
    }
    r += 10;
  }
}
