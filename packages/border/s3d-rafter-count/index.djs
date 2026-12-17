// border/s3d-rafter-count · Lumix geometric instruments, edition D.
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
  clear(#130f0b);
  fill(2,3,W - 4,1,#36271a);
  fill(2,H - 4,W - 4,1,#36271a);
  let i = 0;
  while (i < 11) {
    let x = i * W / 11 + 3;
    let brace = (i + ph / 24) % 11;
    let a = brace == 0 ? #eed69a : (brace < 3 ? #a07f4d : #694f35);
    fill(x,2,2,7,a);
    fill(x + 2,4,2,5,a);
    fill(x + 4,6,2,3,a);
    fill(W - x - 2,H - 9,2,7,a);
    fill(W - x - 4,H - 9,2,5,a);
    fill(W - x - 6,H - 9,2,3,a);
    i++;
  }
  fill(2,14,2,H - 28,#36271a);
  fill(W - 4,14,2,H - 28,#36271a);
}
