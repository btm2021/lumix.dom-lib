// border/s3d-vane-switch · Lumix geometric instruments, edition D.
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
  clear(#121019);
  let c = min(ph,255 - ph) / 10;
  let d = 12 - c;
  let i = 0;
  while (i < 6) {
    let k = i * 3;
    fill(4 + k,4 + i,max(2,c + 3 - i),2,i % 2 == 0 ? #eab292 : #564662);
    fill(W - 8 - k,H - 6 - i,max(2,c + 3 - i),2,#564662);
    fill(4 + k,H - 6 - i,max(2,d + 3 - i),2,#8d657a);
    fill(W - 8 - k,4 + i,max(2,d + 3 - i),2,i % 2 == 0 ? #8d657a : #28213e);
    i++;
  }
  fill(W / 5,2,W * 3 / 5,2,#28213e);
  fill(W / 5,H - 4,W * 3 / 5,2,#28213e);
}
