// bg/s3d-wayfinding-tiles · Lumix geometric instruments, edition D.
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
  clear(#080c19);
  let r = 0;
  while (r < 3) {
    let i = 0;
    while (i < 8) {
      let p = r == 1 ? 255 - ph : ph;
      let x = ((i * 32 + p + 17 * r) % 256) * W / 256;
      let y = r * H / 3 + 1;
      let ww = max(5, W / 11);
      fill(x, y, ww, max(3, H / 6), r == 1 ? #131c2d : #1d2948);
      fill(x, y, max(2, ww / 3), 2, #303966);
      if ((i + r) % 3 == 0) { fill(x + ww - 3, y + 2, 2, 2, #565b8a); }
      i++;
    }
    r++;
  }
}
