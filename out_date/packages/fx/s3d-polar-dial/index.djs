// fx/s3d-polar-dial · Lumix geometric instruments, edition D.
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
  clear(#0b1019);
  let cx = W / 2;
  let cy = H / 2;
  let rr = min(W / 3,H / 3);
  let i = 0;
  while (i < 24) {
    let g = i * 15;
    fill(cx + int(cos(fix(g)) * rr), cy + int(sin(fix(g)) * rr), i % 6 == 0 ? 4 : 2, 2, i % 6 == 0 ? #6bbbc0 : #4b6b7c);
    i++;
  }
  let g1 = ph * 360 / 256;
  let g2 = (360 - g1 / 2) % 360;
  i = 1;
  while (i <= 9) {
    let r = i * rr / 10;
    fill(cx + int(cos(fix(g1)) * r), cy + int(sin(fix(g1)) * r),2,2,#f1c965);
    if (i <= 6) {
      fill(cx + int(cos(fix(g2)) * r), cy + int(sin(fix(g2)) * r),2,2,#6bbbc0);
    }
    i++;
  }
  fill(cx - 2,cy - 2,5,5,#293547);
}
