// bg/s3d-plan-fold · Lumix geometric instruments, edition D.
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
  clear(#08141a);
  let span = W / 9;
  let i = 0;
  while (i < 8) {
    let x = i * span;
    let y = H / 5 + i * H / 22;
    let shift = (ph + i * 31) % 256;
    let open = min(shift, 255 - shift) * span / 150;
    fill(x, y, open + 2, max(3, H / 4), #10292f);
    fill(x, y, span, 2, #205951);
    fill(x + open, y + H / 6, max(2, span - open), 2, #143c43);
    fill(x + span - 2, y + 2, 2, max(3, H / 7), #327f65);
    i++;
  }
}
