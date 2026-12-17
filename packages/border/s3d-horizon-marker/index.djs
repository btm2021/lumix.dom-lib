// border/s3d-horizon-marker · Lumix geometric instruments, edition D.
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
  clear(#0b1015);
  fill(8,4,W - 16,2,#223441);
  fill(8,H - 6,W - 16,2,#223441);
  let i = 0;
  while (i < 8) {
    let y = 4 + i * (H - 8) / 8;
    fill(2,y,i % 2 == 0 ? 6 : 3,2,#4d6873);
    fill(W - 8,y,i % 2 == 0 ? 6 : 3,2,#4d6873);
    i++;
  }
  let d = min(ph,255 - ph) * (W - 20) / 256;
  let a = W / 2 - d;
  let b = W / 2 + d;
  fill(a - 3,2,7,6,#e1bc77);
  fill(b - 3,2,7,6,#75a2a0);
  fill(a - 3,H - 8,7,6,#75a2a0);
  fill(b - 3,H - 8,7,6,#e1bc77);
}
