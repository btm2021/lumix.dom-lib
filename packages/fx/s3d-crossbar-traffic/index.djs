// fx/s3d-crossbar-traffic · Lumix geometric instruments, edition D.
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
  clear(#08131e);
  let x = W / 2;
  let y = H / 2;
  fill(x - W / 3,y - 2,W * 2 / 3,2,#183752);
  fill(x - 1,y - H / 4,2,H / 2,#183752);
  fill(x - 8,y - 7,17,15,#315d75);
  fill(x - 6,y - 5,13,11,#08131e);
  let p = ph % 64;
  fill(x - W / 3 + ph * W / 410,y - 3,6,4,#f2ca8e);
  fill(x + W / 3 - ((ph + 80) % 256) * W / 410,y + 2,6,3,#67a0aa);
  fill(x - 4,y - H / 4 + ((ph + 25) % 256) * H / 780,3,5,#67a0aa);
  fill(x + 3,y + H / 4 - ((ph + 170) % 256) * H / 780,3,5,#f2ca8e);
  fill(x - 3,y - 2,7,5,p < 32 ? #f2ca8e : #67a0aa);
}
