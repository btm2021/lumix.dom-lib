// bg/vinyl 0.1.0: An off-centre vinyl record with grooves, twin rotating highlights and a pickup arm.
let W = 192;
let H = 64;
let cycle = 9700;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #140c28 : (k < 2 ? #301440 : #541c60)) : (k < 4 ? #8c2868 : (k < 5 ? #d84868 : #fca868)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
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
  let radius = min(H / 2 - 3, W / 4);
  let cx = radius + 4;
  let cy = H / 2;
  let y = -radius;
  while (y <= radius) {
    let v = y * 100 / max(1, radius);
    let half = radius * (100 - v * v * (50 + v * v / 250) / 10000) / 100;
    fill(cx - half, cy + y, half * 2 + 1, 1, shade(1));
    y++;
  }
  let a = 0;
  while (a < 360) {
    let u = cos(fix(a));
    let v = sin(fix(a));
    let k = 2;
    let gleam = (a + phase) % 180 < 26;
    while (k < 6) {
      let r = radius * k / 5;
      fill(cx + int(u * fix(r)), cy + int(v * fix(r)), 2, 2, shade(gleam ? 4 : 2));
      k++;
    }
    a += 5;
  }
  fill(cx - 7, cy - 5, 15, 11, shade(4));
  fill(cx - 5, cy - 7, 11, 15, shade(4));
  fill(cx - 1, cy - 1, 3, 3, shade(0));
  fill(cx + int(cos(fix(phase)) * 5), cy - int(sin(fix(phase)) * 5), 2, 2, shade(5));
  fill(cx + radius, 4, 5, cy - 4, shade(3));
  let j = 0;
  while (j < 13) {
    fill(cx + radius - j, cy + j, 3, 3, shade(4));
    j++;
  }
  fill(cx + radius - 14, cy + 10, 6, 6, shade(5));
}
