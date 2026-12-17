// bg/s3d-etched-isobars · Lumix geometric instruments, edition D.
let W = 192;
    let H = 64;
    let cycle = 5600;
    let clockMs = 0;
    let ph = 0;

    export function setup(w: int, h: int, periodIn: time) {
      W = max(16, w);
      H = max(12, h);
      cycle = clamp(int(periodIn), 2400, 12000);
      clockMs = 0;
      ph = 0;
    }

    export function step(dt: time) {
      clockMs = (clockMs + clamp(int(dt), 0, 100)) % cycle;
      ph = clockMs * 256 / cycle;
    }

export function paint() {
  clear(#070b13);
  let cx = W * 3 / 4;
  let row = 0;
  while (row < 7) {
    let y = (row * 7 + 8) * H / 64;
    let rise = row * W / 23 + ph * W / 1700;
    let x = cx - rise;
    let span = min(W - x, rise * 2 + 6);
    fill(x, y, span, 2, row % 3 == 1 ? #224354 : #172b40);
    fill(x + 3, y + 2, 3, 2, #111b29);
    fill(x + span - 6, y - 2, 3, 2, #34707a);
    row++;
  }
}
