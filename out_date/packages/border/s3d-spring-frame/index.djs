// border/s3d-spring-frame · Lumix geometric instruments, edition D.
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
  clear(#0a1215);
  let u = min(ph,255 - ph);
  let pitch = 2 + u / 48;
  let other = 7 - pitch;
  let i = 0;
  while (i < 9) {
    let a = 6 + i * pitch;
    let b = 6 + i * other;
    let off = i % 2 * 3;
    fill(a,3 + off,3,2,#5a9791);
    fill(W - a - 3,H - 5 - off,3,2,#e1db94);
    fill(W - b - 3,3 + off,3,2,#3b6064);
    fill(b,H - 5 - off,3,2,#5a9791);
    i++;
  }
  fill(2,10,2,H - 20,#1c383e);
  fill(W - 4,10,2,H - 20,#1c383e);
  fill(2,H / 2 - 5,4,10,#3b6064);
  fill(W - 6,H / 2 - 5,4,10,#3b6064);
}
