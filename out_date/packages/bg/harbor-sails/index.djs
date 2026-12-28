// bg/harbor-sails 0.1.0: Layered sailing boats with two-tone canvas and broken reflections.
let W = 192;
let H = 64;
let cycle = 19300;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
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
  let sea = H * 3 / 4;
  fill(0, sea, W, H - sea, shade(1));
  let k = 0;
  while (k < 18) {
    let p = (k * 31 + phase * W / 360) % W;
    fill(p, sea + (k * 7) % max(1, H - sea), 6 + k % 5, 1, shade(3));
    k++;
  }
  let i = 0;
  while (i < 2) {
    let x = ((phase + 21 + 144 * i) % 360) * (W + 52) / 360 - 26;
    let y = sea + i * 7 + int(sin(fix(phase * 5 + 15 * i)) * 2);
    let h = H * (5 + 2 * i) / 12;
    let w = h * 3 / 5;
    fill(x, y - h, 2, h, shade(4));
    let j = 0;
    while (j < h - 5) {
      let spread = j / 2;
      fill(x - spread - 1, y - h + j + 3, spread, 1, shade(3 + i));
      if (j > 7) { fill(x + 3, y - h + j + 3, (j - 7) / 2, 1, shade(5)); }
      j++;
    }
    fill(x - w, y, w * 2, 2, shade(4));
    fill(x - w + 3, y + 2, w * 2 - 6, 2, shade(2));
    fill(x - w / 2, y + 5, w, 1, shade(3));
    i++;
  }
}
