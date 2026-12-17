// border/s3d-short-strut · Lumix geometric instruments, edition D.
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
  clear(#090c13);
  let t = min(ph,255 - ph);
  let cant = 3 + t / 28;
  let i = 0;
  while (i < 5) {
    let dx = 3 + i * 3;
    let y = 3 + i;
    let length = cant + 5 - i;
    fill(dx,y,length,2,i < 2 ? #f1cb86 : #54707d);
    fill(W - dx - length,y,length,2,i < 2 ? #f1cb86 : #54707d);
    fill(dx,H - 2 - y,length,2,i < 2 ? #f1cb86 : #54707d);
    fill(W - dx - length,H - 2 - y,length,2,i < 2 ? #f1cb86 : #54707d);
    i++;
  }
  fill(W / 8,2,W * 3 / 4,1,#263048);
  fill(W / 8,H - 3,W * 3 / 4,1,#263048);
  fill(2,H / 4,2,H / 2,#77b6ac);
  fill(W - 4,H / 4,2,H / 2,#77b6ac);
}
