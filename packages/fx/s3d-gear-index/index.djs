// fx/s3d-gear-index · Lumix geometric instruments, edition D.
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
  clear(#110e10);
  let c = W / 2;
  let h = H / 2;
  let i = 0;
  while (i < 16) {
    let g = (i * 22 + ph * 360 / 256) % 360;
    let g2 = (720 + i * 22 - ph * 520 / 256) % 360;
    let x = c - W / 9 + int(cos(fix(g)) * (H / 4));
    let y = h + int(sin(fix(g)) * (H / 4));
    let x2 = c + W / 12 + int(cos(fix(g2)) * (H / 6));
    let y2 = h + int(sin(fix(g2)) * (H / 6));
    fill(x - 1,y - 1,4,4,i % 4 == 0 ? #efc091 : #9a7074);
    fill(x2 - 1,y2 - 1,3,3,i % 4 == 0 ? #9a7074 : #66495a);
    i++;
  }
  fill(c - W / 9 - 5,h - 4,10,8,#352632);
  fill(c + W / 12 - 3,h - 3,6,6,#66495a);
}
