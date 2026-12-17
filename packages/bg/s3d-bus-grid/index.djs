// bg/s3d-bus-grid · Lumix geometric instruments, edition D.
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
  clear(#030912);
  let i = 0;
  while (i < 8) {
    let x = i * W / 8;
    fill(x, 0, 1, H, #0b1b2a);
    i++;
  }
  i = 0;
  while (i < 3) {
    let y = (i + 1) * H / 4;
    let bend = W * (7 + i) / 16;
    fill(0, y, bend, 2, #152b3b);
    fill(bend, y - 6, 2, 8, #152b3b);
    fill(bend, y - 6, W - bend, 2, #152b3b);
    let head = (ph + 63 * i) % 256 * W / 256;
    let hy = head < bend ? y : y - 6;
    fill(head, hy, 7, 2, #427a82);
    fill(head - 8, hy, 4, 2, #1c4555);
    i++;
  }
}
