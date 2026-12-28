// bg/tet-pattern 0.1.0: Five-petal apricot blossoms and diamond knots on a red brocade, glowing in sequence.
let W = 192;
let H = 64;
let cycle = 8600;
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
  fill(0, 0, W, H, #440408);
  let y = 9;
  while (y < H + 8) {
    let x = (y / 22) % 2 == 0 ? 10 : -6;
    while (x < W + 9) {
      let z = int(sin(fix(phase + x * 2 + y * 3)) * 6);
      let flower = z > 4 ? #ec9828 : (z > 0 ? #a44410 : #781808);
      fill(x - 2, y - 7, 5, 6, flower);
      fill(x - 7, y - 3, 6, 5, flower);
      fill(x + 2, y - 3, 6, 5, flower);
      fill(x - 5, y + 2, 5, 5, flower);
      fill(x + 1, y + 2, 5, 5, flower);
      fill(x - 1, y - 1, 3, 4, #ffc044);
      fill(x + 13, y, 7, 2, #88140c);
      fill(x + 15, y - 2, 3, 6, #d45810);
      x += 32;
    }
    y += 22;
  }
}
