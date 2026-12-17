// border/s3d-notch-guard · Lumix geometric instruments, edition D.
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
  clear(#111016);
  fill(6,2,W - 12,2,#2c263b); fill(6,H - 4,W - 12,2,#2c263b);
  fill(2,6,2,H - 12,#2c263b); fill(W - 4,6,2,H - 12,#2c263b);
  let x = min(ph,255 - ph) * (W - 22) / 128 + 7;
  let y = min(ph,255 - ph) * (H - 22) / 128 + 7;
  fill(x,2,12,3,#a67883); fill(x,2,3,8,#efd392);
  fill(W - 12 - x,H - 5,12,3,#a67883); fill(W - 3 - x,H - 10,3,8,#efd392);
  fill(2,y,4,12,#503c5a); fill(2,y,9,3,#efd392);
  fill(W - 6,H - 12 - y,4,12,#503c5a); fill(W - 11,H - 3 - y,9,3,#efd392);
}
