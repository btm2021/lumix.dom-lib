// bg/dunes 0.1.0: Three silhouettes of drifting sand dunes with parallax and a sunlit ridge.
let W = 192;
let H = 64;
let cycle = 18600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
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
  let x = 0;
  while (x < W) {
    let a = x * 360 / W;
    let far = H * (21 + int(sin(fix(2 * a + phase)) * 5) + int(cos(fix(a * 5 + phase)) * 2)) / 64;
    let middle = H * (36 + int(sin(fix(a * 2 + phase * 2)) * 7)) / 64;
    let near = H * (50 + int(cos(fix(a * 2 + phase * 3)) * 6)) / 64;
    fill(x, 0, 3, far, shade(0));
    fill(x, far, 3, middle - far, shade(3));
    fill(x, middle, 3, near - middle, shade(2));
    fill(x, near, 3, 2, shade(4));
    fill(x, near + 2, 3, H - near - 2, shade(1));
    x += 3;
  }
}
