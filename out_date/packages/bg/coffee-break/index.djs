// bg/coffee-break 0.1.0: Steam curls above a ceramic cup on a little saucer.
let W = 192;
let H = 64;
let cycle = 6600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #1c0410 : (k < 2 ? #380c1c : #68102c)) : (k < 4 ? #981438 : (k < 5 ? #d44448 : #fcbc78)); }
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
  let cx = W / 6;
  let top = H * 9 / 16;
  fill(cx - 24, top + 20, 49, 2, shade(3));
  fill(cx - 18, top + 22, 36, 2, shade(2));
  fill(cx + 11, top + 2, 15, 11, shade(4));
  fill(cx + 14, top + 5, 9, 5, shade(0));
  fill(cx - 16, top, 33, 11, shade(4));
  fill(cx - 14, top + 10, 29, 5, shade(4));
  fill(cx - 10, top + 15, 21, 4, shade(3));
  fill(cx - 13, top + 2, 27, 3, #401804);
  fill(cx - 14, top, 29, 1, shade(5));
  fill(cx - 11, top + 7, 3, 6, shade(5));
  let n = 0;
  while (n < 3) {
    let y = 0;
    while (y < top - 6) {
      let dx = int(sin(fix(phase * 2 + 14 * y + n * 100)) * 3);
      let c = ((phase + 120 * n + y * 8) % 360) / 90;
      fill(cx - 9 + n * 9 + dx, top - 5 - y, (y < top / 2 ? 3 : 2), 2, shade(y > top * 2 / 3 ? 1 : 2 + c / 2));
      y += 2;
    }
    n++;
  }
}
