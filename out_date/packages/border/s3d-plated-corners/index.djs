// border/s3d-plated-corners · Lumix geometric instruments, edition D.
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
  clear(#071211);
  fill(3,3,W - 6,2,#1e4032); fill(3,H - 5,W - 6,2,#1e4032);
  fill(3,3,2,H - 6,#1e4032); fill(W - 5,3,2,H - 6,#1e4032);
  let i = 0;
  while (i < 7) {
    let x = 6 + i * (W / 12);
    let active = i == ph / 36 ? #e4ce84 : #3e7455;
    fill(x,2,5,5,active);
    fill(W - x - 5,H - 7,5,5,active);
    fill(x + 2,4,1,1,#071211);
    fill(W - x - 3,H - 5,1,1,#071211);
    i++;
  }
  let y = 8 + ph * max(1,H - 24) / 256;
  fill(2,y,5,5,#79a46e); fill(W - 7,H - 5 - y,5,5,#79a46e);
}
