// fx/s3d-splice-plate · Lumix geometric instruments, edition D.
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
  clear(#0d111a);
  let y = H * 2 / 5;
  let a = min(ph,255 - ph) * W / 265;
  let b = W - a;
  fill(a - W / 5,y - 5,W / 3,5,#233444);
  fill(b - W / 4,y + 8,W / 3,5,#44727d);
  let i = 0;
  while (i < 6) {
    fill(a - W / 5 + i * W / 17,y - 4,3,2,#e7b472);
    fill(b - W / 4 + i * W / 17,y + 9,3,2,#0d111a);
    i++;
  }
  fill(W / 2 - 2,y - 9,4,26,#9a5c3f);
  fill(W / 2 - 6,y - 6,12,2,#e7b472);
  fill(W / 2 - 6,y + 12,12,2,#e7b472);
}
