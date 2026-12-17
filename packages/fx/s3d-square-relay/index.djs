// fx/s3d-square-relay · Lumix geometric instruments, edition D.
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
  clear(#0c0919);
  let x0 = W / 4;
  let x1 = W * 3 / 4;
  let y0 = H / 4;
  let y1 = H * 3 / 4;
  fill(x0,y0,x1 - x0,2,#2b224f);
  fill(x0,y1,x1 - x0,2,#2b224f);
  fill(x0,y0,2,y1 - y0,#2b224f);
  fill(x1,y0,2,y1 - y0,#2b224f);
  fill(x0 - 3,y0 - 3,7,7,#53417a);
  fill(x1 - 3,y1 - 3,7,7,#53417a);
  let i = 0;
  while (i < 3) {
    let u = (ph + i * 85) % 256;
    let edge = u / 64;
    let q = u % 64;
    let x = edge == 0 ? x0 + (x1 - x0) * q / 64 : (edge == 1 ? x1 : (edge == 2 ? x1 - (x1 - x0) * q / 64 : x0));
    let y = edge == 0 ? y0 : (edge == 1 ? y0 + (y1 - y0) * q / 64 : (edge == 2 ? y1 : y1 - (y1 - y0) * q / 64));
    fill(x - 3,y - 3,6,6,i == 0 ? #f8c77f : #a96a94);
    i++;
  }
}
