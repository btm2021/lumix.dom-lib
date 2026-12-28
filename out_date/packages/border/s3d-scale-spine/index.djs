// border/s3d-scale-spine · Lumix geometric instruments, edition D.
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
  clear(#091019);
  let i = 0;
  while (i < 23) {
    let x = 3 + i * (W - 7) / 23;
    let h = i % 5 == 0 ? 7 : 3;
    fill(x,2,2,h,i % 5 == 0 ? #809da3 : #3d5a73);
    fill(x,H - h - 2,2,h,i % 5 == 0 ? #809da3 : #3d5a73);
    i++;
  }
  fill(2,10,2,H - 20,#243046); fill(W - 4,10,2,H - 20,#243046);
  let p = min(ph,255 - ph) * (W - 16) / 128;
  fill(6 + p,2,5,6,#f5cc78);
  fill(W - p - 11,H - 8,5,6,#f5cc78);
}
