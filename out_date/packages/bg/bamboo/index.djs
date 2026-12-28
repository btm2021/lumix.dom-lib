// bg/bamboo 0.1.0: Segmented bamboo stems with pairs of leaves bending in a travelling gust.
let W = 192;
let H = 64;
let cycle = 8900;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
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
  let stem = 0;
  while (stem < 6) {
    let base = (stem < 3 ? (stem * 10 + 4) : (100 - (stem - 3) * 10 - 4)) * W / 100;
    let wind = int(sin(fix(phase + stem * 52)) * 5);
    let j = 0;
    while (j < 6) {
      let y = H - (j + 1) * H / 6;
      let x = base + wind * j / 4;
      fill(x, y, 5, H / 6 + 1, shade(2));
      fill(x + 1, y, 1, H / 6 + 1, shade(4));
      fill(x - 1, y, 7, 2, shade(3));
      if ((stem + j) % 3 == 1) {
        let k = 0;
        while (k < 5) {
          let rise = k * (8 + wind) / 6;
          fill(x + 5 + k * 2, y - rise, 3, 4 - k / 2, shade(4));
          fill(x - 3 - k * 2, y - (k * 2 - rise / 2), 3, 4 - k / 2, shade(3));
          k++;
        }
      }
      j++;
    }
    stem++;
  }
}
