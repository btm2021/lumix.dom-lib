// bg/prism 0.1.0: A pencil of white light split into a gently moving spectrum by a dark prism.
let W = 192;
let H = 64;
let cycle = 10800;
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
  let mid = W / 2;
  let cy = H / 2;
  let extent = H / 3;
  let spread = 16 + int(sin(fix(phase)) * 6);
  let y = 0;
  while (y < 2 * extent) {
    let span = y * 3 / 5;
    fill(mid - span, cy - extent + y, 2 * span + 1, 1, #101838);
    fill(mid - span - 1, cy - extent + y, 2, 1, #5880ac);
    fill(mid + span, cy - extent + y, 2, 1, #304c78);
    y++;
  }
  fill(mid - extent * 6 / 5, cy + extent, extent * 12 / 5 + 1, 2, #3c6090);
  fill(0, cy - 1, mid - extent * 3 / 5, 2, #acc4d8);
  fill(mid - extent * 3 / 5, cy - 1, extent * 6 / 5, 2, #48547c);
  let i = 0;
  while (i < 6) {
    let ray = i == 0 ? #bc1818 : (i == 1 ? #c86414 : (i == 2 ? #c09c08 : (i == 3 ? #08a864 : (i == 4 ? #146cdc : #8030d8))));
    let x = 0;
    let fromx = mid + extent * 3 / 5;
    while (x < W - fromx) {
      let yy = cy + ((2 * i - 5) * spread * x) / max(1, (W - fromx) * 5);
      fill(fromx + x, yy, 3, 2, ray);
      x += 3;
    }
    i++;
  }
}
