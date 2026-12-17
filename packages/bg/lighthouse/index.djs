// bg/lighthouse 0.1.0: A tapered coastal beacon casting a slowly tilting beam above the water.
let W = 192;
let H = 64;
let cycle = 11600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8)); }
  return k < 3 ? (k < 1 ? #140c28 : (k < 2 ? #301440 : #541c60)) : (k < 4 ? #8c2868 : (k < 5 ? #d84868 : #fca868));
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
  let cy = H / 3;
  let cx = W / 6;
  let tilt = int(sin(fix(phase)) * 12);
  let i = 0;
  while (i < W - cx) {
    let y = cy + tilt * i / W;
    let half = 1 + i * H / W / 5;
    fill(cx + i, y - half, 3, half * 2, shade(1));
    fill(cx + i, y - half / 2, 3, half, shade(2));
    i += 3;
  }
  let sea = H * 4 / 5;
  fill(0, sea, W, H - sea, shade(1));
  let r = 0;
  while (r < 4) {
    fill(cx - r - 4, cy + 4 + r * 6, 9 + r * 2, 6, (r % 2 == 0 ? shade(3) : #b84428));
    r++;
  }
  fill(cx - 16, sea - 4, 33, 6, shade(2));
  fill(cx - 25, sea, 51, 3, shade(3));
  fill(cx - 6, cy - 3, 13, 8, shade(4));
  fill(cx - 4, cy - 2, 9, 5, #ffdc84);
  fill(cx - 7, cy - 5, 15, 2, #c04c20);
  fill(cx - 3, cy - 7, 7, 2, #c04c20);
  let k = 0;
  while (k < 12) {
    fill((k * 37 + phase * W / 360) % W, sea + 4 + (k * 5) % 8, 10, 1, shade(3));
    k++;
  }
}
