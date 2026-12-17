// bg/flag-vn 0.1.0: A centred Vietnamese flag with a gentle red fabric glint behind its upright gold star.
let W = 192;
let H = 64;
let cycle = 8200;
let elapsed = 0;
let phase = 0;

// Inner and outer extents of the right half of a regular five-pointed star, in % of radius.
let inner: int[40] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 13, 20, 27, 33, 40, 47, 54, 0, 0, 0, 0];
let outer: int[40] = [1, 2, 4, 6, 7, 9, 11, 12, 14, 15, 17, 19, 20, 22, 90, 84, 77, 70, 63, 56, 49, 42, 37, 38, 40, 41, 43, 45, 46, 48, 50, 51, 53, 54, 56, 58, 0, 0, 0, 0];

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
  let unit = max(1, min(H / 2, W / 3));
  let wide = unit * 3;
  let left = (W - wide) / 2;
  let top = H / 2 - unit;
  let x = 0;
  while (x < wide) {
    let wave = int(cos(fix(x * 360 / wide - phase)) * 8);
    fill(left + x, top, min(2, wide - x), 2 * unit, wave < -4 ? #880008 : (wave < 1 ? #a00408 : (wave < 6 ? #b4080c : #cc100c)));
    x += 2;
  }
  let radius = max(1, unit * 3 / 5);
  let y = 0;
  while (y < radius * 2) {
    let i = y * 20 / radius;
    let a = (inner[i] * radius + 50) / 100;
    let b = (outer[i] * radius + 50) / 100;
    if (b > 0 || y == 0) {
      fill(W / 2 + a, H / 2 + y - radius, b - a + 1, 1, #ffd400);
      fill(W / 2 - b, H / 2 + y - radius, b - a + 1, 1, #ffd400);
    }
    y++;
  }
}
