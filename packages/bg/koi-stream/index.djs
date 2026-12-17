// bg/koi-stream 0.1.0: Two koi drifting in opposite directions with swishing fins and white markings.
let W = 192;
let H = 64;
let cycle = 16200;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041810 : (k < 2 ? #083028 : #185040)) : (k < 4 ? #308058 : (k < 5 ? #88b860 : #ecda78)); }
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
  fill(0, 0, W, H, shade(0));
  let line = 0;
  while (line < 14) {
    let u = (line * 43 + phase * W / 360) % W;
    fill(u, (line * 31 + 4) % H, 4 + line % 4 * 3, 1, shade(2));
    line++;
  }
  let i = 0;
  while (i < 2) {
    let dir = i == 0 ? 1 : -1;
    let p = ((phase + 34 + i * 94) % 360) * (W + 54) / 360 - 27;
    let x = i == 0 ? p : W - p;
    let y = H * (i * 3 + 1) / 5 + int(sin(fix(phase * 2 + 75 * i)) * 4);
    let tail = int(sin(fix(phase * 7 + 61 * i)) * 3);
    let red = i == 0 ? #ec6820 : #c43028;
    fill(x - 12, y - 2, 25, 5, red);
    fill(x - 8, y - 4, 17, 9, #ecbc84);
    fill(x - 3, y - 4, 7, 6, red);
    fill(x + 5 * dir - 2, y, 5, 4, red);
    fill(x + 8 * dir, y - 1, 2, 2, #0c1020);
    fill(x - 2, y - 7, 4, 3, red);
    fill(x - 2, y + 5, 4, 3, red);
    fill(x - 15 * dir - 2, y - 3 + tail, 5, 7, red);
    fill(x - 19 * dir - 2, y - 6 + tail, 5, 5, #dc8c50);
    fill(x - 19 * dir - 2, y + 2 + tail, 5, 5, #dc8c50);
    i++;
  }
}
