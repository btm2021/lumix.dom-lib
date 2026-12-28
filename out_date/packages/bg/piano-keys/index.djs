// bg/piano-keys 0.1.0: A small keyboard playing an original looping chord pattern in light.
let W = 192;
let H = 64;
let cycle = 9800;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94)); }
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
  let base = H * 2 / 3;
  let chord = phase / 90;
  let root = chord == 0 ? 0 : (chord == 1 ? 5 : (chord == 2 ? 3 : 4));
  let beat = (phase % 90) / 30;
  let i = 0;
  while (i < 21) {
    let x = i * W / 21;
    let width = max(1, (i + 1) * W / 21 - x - 1);
    let n = i - root - 7;
    let active = n == 0 || (n == 2 && beat >= 1) || (n == 4 && beat >= 2);
    fill(x, base + (active ? 2 : 0), width, H - base, shade(active ? 5 : 3));
    if (active) { fill(x, base - 7, width, 3, shade(4)); }
    i++;
  }
  let j = 0;
  while (j < 21) {
    if (j % 7 != 2 && j % 7 != 6) {
      let key = (j + 1) * W / 21;
      fill(key - 3, base, 5, (H - base) * 3 / 5, shade(0));
    }
    j++;
  }
}
