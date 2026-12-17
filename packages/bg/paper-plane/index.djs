// bg/paper-plane 0.1.0: A folded paper plane following a gentle arc with a dashed contrail.
let W = 192;
let H = 64;
let cycle = 16400;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
  return k < 3 ? (k < 1 ? #180c1c : (k < 2 ? #341424 : #602434)) : (k < 4 ? #943428 : (k < 5 ? #d47028 : #f8bc50));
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
  let span = W + 88;
  let cx = ((phase + 30) % 360) * span / 360 - 18;
  let cy = H * 2 / 3 + int(sin(fix(cx * 360 / W)) * fix(H / 6));
  let n = 0;
  while (n < 7) {
    let x = cx - 17 - n * 8;
    let y = H * 2 / 3 + int(sin(fix(x * 360 / W)) * fix(H / 6));
    fill(x, y, 4, 2, shade(4 - n / 2));
    n++;
  }
  let c = 0;
  while (c < 30) {
    let top = (30 - c) / 3;
    let low = (30 - c) / 4;
    let x = cx + c - 10;
    fill(x, cy - top, 1, top + 1, shade(4));
    if (c > 5) { fill(x, cy + 1, 1, low, shade(3)); }
    fill(x, cy - top, 1, 1, shade(5));
    c++;
  }
  fill(cx - 4, cy, 14, 1, shade(2));
}
