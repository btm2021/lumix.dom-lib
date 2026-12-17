// bg/neon-grid 0.1.0: A striped half sun above a synthwave floor receding towards the horizon.
let W = 192;
let H = 64;
let cycle = 5100;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #100c30 : (k < 2 ? #241048 : #401870)) : (k < 4 ? #68349c : (k < 5 ? #b450b8 : #f8a0b0)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8)); }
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
  let mid = W / 2;
  let horizon = H * 9 / 16;
  let radius = min(horizon - 1, W / 4);
  let i = 0;
  while (i < radius) {
    let v = clamp((radius - i - 1) * 100 / radius, 0, 100);
    let half = radius * (100 - v * v * (50 + v * v / 250) / 10000) / 100;
    if (i < radius / 2 || (i % 5) < 3) {
      fill(mid - half, horizon - radius + i, 2 * half + 1, 1, (i < radius / 3 ? #ec9040 : (i < radius * 2 / 3 ? #cc3850 : #841060)));
    }
    i++;
  }
  fill(0, horizon, W, H - horizon, shade(0));
  let y = 0;
  while (y < H - horizon) {
    let gap = 6 + y * 30 / (H - horizon);
    let k = -5;
    while (k <= 5) {
      fill(mid + k * gap, horizon + y, 2, 1, shade(2));
      k++;
    }
    y++;
  }
  let k = 0;
  while (k < 5) {
    let v = clamp((k + 1) * 72 - phase / 5, 0, 360);
    fill(0, horizon + v * v * (H - horizon) / 129600, W, 1, shade(4));
    k++;
  }
  fill(0, horizon, W, 2, shade(3));
}
