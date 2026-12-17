// fx/s3d-dot-splitter · Lumix geometric instruments, edition D.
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
  clear(#08151a);
  let c = W / 2;
  let y = H / 2;
  fill(c - 2,y - H / 4,4,H / 2,#1e4047);
  fill(c - 7,y - 6,14,2,#79a07c);
  fill(c - 7,y + 4,14,2,#79a07c);
  let j = 0;
  while (j < 9) {
    let u = (ph + j * 29) % 256;
    let gap = u * (W / 3) / 256;
    let rise = u * u * (H / 4) / 65536;
    fill(c - gap,y - rise,3,3,j % 3 == 0 ? #dfdca5 : #3c7c81);
    fill(c + gap,y + rise,3,3,j % 3 == 0 ? #dfdca5 : #3c7c81);
    if (j % 2 == 0) {
      fill(c - gap,y + rise,2,2,#1e4047);
      fill(c + gap,y - rise,2,2,#1e4047);
    }
    j++;
  }
}
