// bg/circuit-board 0.1.0: Tiny packets travel between solder pads and a central integrated circuit.
let W = 192;
let H = 64;
let cycle = 5600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878)); }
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
  let mid = W / 2;
  let face = W / 8;
  let half = min(H / 3, 20);
  let k = 0;
  while (k < 2) {
    let dir = k * 2 - 1;
    let edge = mid + dir * face;
    let i = 0;
    while (i < 6) {
      let y = H / 2 + (i * 2 - 5) * half / 7;
      let bend = 12 + 3 * abs(i * 2 - 5);
      let dist = 3 + abs(i * 2 - 5);
      let dy = i > 2 ? 1 : -1;
      let span = mid - face - 6 - i * 27 % 17;
      fill(edge + (dir == 1 ? 0 : -bend), y, bend, 2, shade(2));
      let t = 0;
      while (t < dist) {
        fill(edge + dir * (bend + t), y + dy * t, 2, 2, shade(2));
        t++;
      }
      fill(edge + dir * (dir == 1 ? bend + dist : span), y + dy * dist, max(0, span - bend - dist), 2, shade(2));
      fill(edge + dir * span - 2, y + dy * dist - 2, 5, 5, shade(3));
      let unit = (phase + 71 * i + 17 * k) % 360;
      let px = (360 - unit) * span / 360;
      fill(edge + dir * px - 1, y + dy * clamp(px - bend, 0, dist), 3, 2, shade(5));
      fill(edge + (dir == 1 ? 0 : -6), y, 6, 2, shade(4));
      i++;
    }
    k++;
  }
  fill(mid - face, H / 2 - half, 2 * face, 2 * half, shade(3));
  fill(mid - face + 2, H / 2 - half + 2, 2 * face - 4, 2 * half - 4, shade(0));
  fill(mid - face + 5, H / 2 - half + 5, 4, 4, shade(4));
}
