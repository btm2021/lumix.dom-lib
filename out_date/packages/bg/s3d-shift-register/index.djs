// bg/s3d-shift-register · Lumix geometric instruments, edition D.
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
  clear(#0a0910);
  let y = 0;
  while (y < 4) {
    let r = (y + 1) * H / 5;
    let i = 0;
    while (i < 10) {
      let code = i + ph / 16 + 3 * y;
      let x = (i * W / 10) + 3;
      fill(x, r, max(1, W / 10 - 5), 3, code % (2 + y) == 0 ? #2b4850 : #171724);
      if (code % 6 == 0) {
        fill(x, r, min(4, W / 10), 3, #4d6874);
      }
      fill(x, r + 4, max(1, W / 10 - 5), 1, #212840);
      i++;
    }
    y++;
  }
}
