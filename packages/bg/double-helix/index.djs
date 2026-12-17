// bg/double-helix 0.1.0: Two molecular strands turning around paired rungs with alternating depth.
let W = 192;
let H = 64;
let cycle = 8500;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #100c30 : (k < 2 ? #241048 : #401870)) : (k < 4 ? #68349c : (k < 5 ? #b450b8 : #f8a0b0)); }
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
  let x = 0;
  while (x < W) {
    let a = x * 720 / W + phase;
    let delta = int(sin(fix(a)) * fix(H / 4));
    let front = int(cos(fix(a)) * 10) > 0;
    let cy = H / 2;
    if (x % 9 == 0) { fill(x, cy - abs(delta), 2, 2 * abs(delta), shade(2)); }
    let d = front ? delta : -delta;
    fill(x, cy - d - 1, 4, 3, shade(3));
    fill(x, cy + d - 2, 4, 5, front ? shade(4) : shade(5));
    x += 3;
  }
}
