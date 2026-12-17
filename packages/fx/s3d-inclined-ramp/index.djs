// fx/s3d-inclined-ramp · Lumix geometric instruments, edition D.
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
  clear(#111512);
  let x0 = W / 9;
  let row = H * 3 / 4;
  let w = W / 5;
  let i = 0;
  while (i < 4) {
    let y = row - i * H / 9;
    fill(x0 + i * w,y,w,2,#507353);
    if (i < 3) { fill(x0 + (i + 1) * w,y - H / 9,2,H / 9 + 2,#82a36d); }
    i++;
  }
  i = 0;
  while (i < 3) {
    let u = (ph + i * 85) % 256;
    let s = u / 64;
    let rise = row - s * H / 9;
    let x = x0 + s * w + u % 64 * w / 64;
    fill(x,rise - 6,8,5,i == 0 ? #e6cd86 : #223b2b);
    fill(x + 1,rise - 6,2,2,#82a36d);
    i++;
  }
}
