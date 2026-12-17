// bg/wind-farm 0.1.0: Slowly rotating three-bladed wind turbines on two distant hills.
let W = 192;
let H = 64;
let cycle = 15900;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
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
  let x = 0;
  while (x < W) {
    let ridge = H * 4 / 5 + int(sin(fix(x * 540 / W)) * 5);
    fill(x, ridge, 4, H - ridge, shade(1));
    fill(x, ridge, 4, 2, shade(2));
    x += 4;
  }
  let i = 0;
  while (i < 3) {
    let cx = W * (i * 3 + 1) / 8;
    let cy = H * (i == 1 ? 5 : 3) / 8;
    let span = (i == 1 ? 10 : 17);
    fill(cx - 1, cy, 3, H * 4 / 5 - cy + 5, shade(3));
    let b = 0;
    while (b < 3) {
      let a = b * 120 + (i == 1 ? phase : phase * 2) + i * 55;
      let u = cos(fix(a));
      let v = sin(fix(a));
      let k = 0;
      while (k < span) {
        let width = k < span / 2 ? 3 : 2;
        fill(cx + int(u * fix(k)) - 1, cy + int(v * fix(k)) - 1, width, width, shade(4));
        k++;
      }
      b++;
    }
    fill(cx - 2, cy - 2, 5, 5, shade(5));
    i++;
  }
}
