// fx/s3d-rebound-masses · Lumix geometric instruments, edition D.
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
  clear(#0e1012);
  let top = H * 5 / 16;
  fill(W / 12,top - 3,W * 5 / 6,2,#24353a);
  let i = 0;
  while (i < 3) {
    let x = (i + 1) * W / 4;
    let a = ((ph * 360 / 256) + 96 * i) % 360;
    let dx = int(sin(fix(a)) * (W / 10));
    let yy = H * 5 / 8 - abs(dx) * H / W;
    let rung = 1;
    while (rung <= 7) {
      fill(x + dx * rung / 7, top + (yy - top) * rung / 7, 2, 2, #387773);
      rung++;
    }
    fill(x + dx - 4, yy, 8, 6, i == 1 ? #edd39a : #879b74);
    fill(x - 3, top - 2, 7, 3, #879b74);
    i++;
  }
}
