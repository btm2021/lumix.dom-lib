// bg/ferris-wheel 0.1.0: Eight suspended gondolas turning on a lit observation wheel.
let W = 192;
let H = 64;
let cycle = 19700;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #100c30 : (k < 2 ? #241048 : #401870)) : (k < 4 ? #68349c : (k < 5 ? #b450b8 : #f8a0b0)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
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
  let cy = H * 2 / 5;
  let rad = max(4, min(H / 3, W / 6));
  let cx = rad + 9;
  let t = 0;
  while (t < H - cy) {
    fill(cx + t / 2, cy + t, 3, 1, shade(2));
    fill(cx - t / 2, cy + t, 3, 1, shade(2));
    t++;
  }
  fill(cx - rad, H - 3, 2 * rad + 2, 3, shade(3));
  let a = 0;
  while (a < 360) {
    let x = int(cos(fix(a)) * fix(rad));
    let y = int(sin(fix(a)) * fix(rad));
    fill(cx + x, cy + y, 2, 2, shade(3));
    a += 4;
  }
  let i = 0;
  while (i < 8) {
    let b = phase + 45 * i;
    let u = cos(fix(b));
    let v = sin(fix(b));
    let k = 0;
    while (k < rad) {
      fill(cx + int(u * fix(k)), cy + int(v * fix(k)), 2, 2, shade(2));
      k++;
    }
    let x = cx + int(u * fix(rad));
    let y = cy + int(v * fix(rad));
    fill(x - 3, y, 7, 2, shade(4 + i % 2));
    fill(x - 2, y + 2, 5, 4, shade(3 + i % 2));
    fill(x - 1, y + 2, 3, 2, shade(0));
    i++;
  }
  fill(cx - 2, cy - 2, 5, 5, shade(5));
}
