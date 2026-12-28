// bg/paper-fans 0.1.0: Folding paper fans opening from offset pivots along the bottom of the panel.
let W = 192;
let H = 64;
let cycle = 12000;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #1c0410 : (k < 2 ? #380c1c : #68102c)) : (k < 4 ? #981438 : (k < 5 ? #d44448 : #fcbc78)); }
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
  let i = 0;
  while (i < 4) {
    let cx = W * (i * 2 + 1) / 8;
    let span = 50 + int(sin(fix(phase + i * 90)) * 27);
    let k = 0;
    while (k <= 12) {
      let ang = k * span / 6 - span;
      let u = sin(fix(ang));
      let v = cos(fix(ang));
      let r = 4;
      while (r <= 22) {
        fill(cx + int(u * fix(r)) - 1, H - 4 - int(v * fix(r)), 3, 3, shade(k % 2 + 2));
        r += 2;
      }
      fill(cx + int(u * 23) - 1, H - 4 - int(v * 23), 3, 3, shade(4));
      k++;
    }
    fill(cx - 2, H - 6, 5, 5, shade(5));
    i++;
  }
}
