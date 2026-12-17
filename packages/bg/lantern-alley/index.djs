// bg/lantern-alley 0.1.0: Ribbed silk lanterns swaying on a suspended cable with golden tassels.
let W = 192;
let H = 64;
let cycle = 5200;
let elapsed = 0;
let phase = 0;

/** Initialise the opaque layer from the canvas size and its Studio controls. */
export function setup(w: int, h: int, period: int) {
  W = max(1, w);
  H = max(1, h);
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
    let sag = int(sin(fix(x * 180 / W)) * 7);
    fill(x, sag, 3, 2, #583414);
    x += 3;
  }
  let i = 0;
  while (i < 5) {
    let peg = (2 * i + 1) * W / 10;
    let drop = 6 + int(sin(fix(i * 36 + 18)) * 7) + (i % 2) * 5;
    let sway = int(sin(fix(phase + 58 * i)) * 4);
    let cx = peg + sway;
    fill(peg, drop - 6 - (i % 2) * 5, 2, 9 + (i % 2) * 5, #885424);
    fill(cx - 5, drop, 11, 3, #dc8c20);
    fill(cx - 6, drop + 3, 13, 18, #8c100c);
    fill(cx - 9, drop + 6, 19, 12, #a01c10);
    fill(cx - 4, drop + 3, 9, 18, #c42c0c);
    fill(cx - 1, drop + 3, 3, 18, #ec6810);
    fill(cx - 7, drop + 7, 1, 10, #e04410);
    fill(cx + 7, drop + 7, 1, 10, #e04410);
    fill(cx - 5, drop + 21, 11, 3, #dc8c20);
    fill(cx + sway / 2 - 1, drop + 24, 3, 6, #ec9c2c);
    i++;
  }
}
