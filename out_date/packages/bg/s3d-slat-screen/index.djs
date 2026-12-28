// bg/s3d-slat-screen · Lumix geometric instruments, edition D.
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
  clear(#12100e);
  let i = 0;
  while (i < 8) {
    let u = (i * 32 + ph) % 256;
    let x = u * W / 256;
    let span = max(4,W / 14);
    let offset = (i % 3) * H / 14;
    fill(x, 0, span, H / 3 + offset, #221912);
    fill(x, H / 3 + offset, span, 2, #705336);
    fill(x + span / 3, H / 2 + offset, span, H / 3, #302015);
    fill(x + span / 3, H / 2 + offset, 2, H / 3, #4e3321);
    i++;
  }
}
