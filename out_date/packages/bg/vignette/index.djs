// bg/vignette 0.1.0: A breathing, rounded light well with dark corners framing a central caption.
let W = 192;
let H = 64;
let cycle = 10100;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #180c04 : (k < 2 ? #381c0c : #603c14)) : (k < 4 ? #98602c : (k < 5 ? #b89450 : #fcdc94)); }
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
  let spread = 7 + int(sin(fix(phase)) * 4);
  let k = 0;
  let x = 0;
  let y = 0;
  while (k < 3) {
    let nx = (k + 1) * W * spread / 192;
    let ny = (k + 1) * H * spread / 128;
    let col = shade(k);
    fill(x, y, W - 2 * x, ny - y, col);
    fill(x, H - ny, W - 2 * x, ny - y, col);
    fill(x, ny, nx - x, H - 2 * ny, col);
    fill(W - nx, ny, nx - x, H - 2 * ny, col);
    let corner = max(1,(nx - x) / 2);
    fill(nx, ny, corner, corner, col);
    fill(W - nx - corner, ny, corner, corner, col);
    fill(nx, H - ny - corner, corner, corner, col);
    fill(W - nx - corner, H - ny - corner, corner, corner, col);
    x = nx;
    y = ny;
    k++;
  }
  let dx = max(1, x / 6);
  let dy = max(1, y / 6);
  fill(x + dx, y, W - 2 * (x + dx), H - 2 * y, shade(3));
  fill(x, y + dy, dx, H - 2 * (y + dy), shade(3));
  fill(W - x - dx, y + dy, dx, H - 2 * (y + dy), shade(3));
}
