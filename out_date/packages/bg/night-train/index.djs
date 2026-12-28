// bg/night-train 0.1.0: A lit passenger train sliding across a low viaduct with a moving headlamp.
let W = 192;
let H = 64;
let cycle = 16400;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #180c1c : (k < 2 ? #341424 : #602434)) : (k < 4 ? #943428 : (k < 5 ? #d47028 : #f8bc50)); }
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
  let rail = H * 4 / 5;
  fill(0, rail, W, 3, shade(3));
  let k = 0;
  while (k < W) {
    fill(k, rail + 3, 9, H - rail, shade(1));
    fill(k - 3, rail + 3, 15, 3, shade(2));
    k += 25;
  }
  let x = ((phase + 79) % 360) * (W + 142) / 360 - 20;
  let n = 0;
  while (n < 3) {
    let right = x - n * 39;
    fill(right - 37, rail - 16, 36, 13, shade(2));
    fill(right - 37, rail - 6, 36, 2, shade(4));
    fill(right - 39, rail - 5, 3, 2, shade(1));
    fill(right - 34, rail - 3, 6, 3, shade(3));
    fill(right - 10, rail - 3, 6, 3, shade(3));
    let j = 0;
    while (j < 4) {
      fill(right - 34 + j * 8, rail - 13, 5, 5, shade(j == 1 && n == 1 ? 3 : 5));
      j++;
    }
    n++;
  }
  fill(x - 1, rail - 12, 4, 9, shade(3));
  fill(x + 3, rail - 9, 2, 3, #fcac28);
  let a = 0;
  while (a < 12) {
    fill(x + a + 5, rail - 8 - a / 4, 1, 2 + a / 2, #542c08);
    a++;
  }
}
