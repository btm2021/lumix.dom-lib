// bg/bricks 0.1.0: A travelling diagonal sheen over offset rows of bevelled bricks.
let W = 192;
let H = 64;
let cycle = 11700;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #180c1c : (k < 2 ? #341424 : #602434)) : (k < 4 ? #943428 : (k < 5 ? #d47028 : #f8bc50)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
  return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8));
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
    let x = -((r / 8) % 2) * 10;
    while (x < W) {
      let a = abs(((x + r + 32 + phase * 3 / 4) % 270) - 135);
      let n = a < 14 ? 3 : (a < 30 ? 2 : 1);
      fill(x, r, 19, 7, shade(n));
      fill(x + 1, r, 17, 1, shade(n + 1));
      x += 20;
    }
    r += 8;
  }
}
