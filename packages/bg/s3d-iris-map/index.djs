// bg/s3d-iris-map · Lumix geometric instruments, edition D.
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
  clear(#0c0a12);
  let cx = W * 3 / 4;
  let cy = H / 2;
  let a = ph * 360 / 256;
  let i = 0;
  while (i < 12) {
    let theta = (i * 30 + a) % 360;
    let vx = cos(fix(theta));
    let vy = sin(fix(theta));
    let x = cx + int(vx * (W / 5));
    let y = cy + int(vy * (H / 3));
    fill(x, y, i % 2 == 0 ? 8 : 3, 2, i % 3 == 0 ? #814d60 : #503748);
    let t = (i * 30 + 360 - a) % 360;
    fill(cx + int(cos(fix(t)) * (W / 9)), cy + int(sin(fix(t)) * (H / 6)), 4, 2, #35243b);
    i++;
  }
  fill(cx - W / 5, cy, W / 3, 1, #19142a);
}
