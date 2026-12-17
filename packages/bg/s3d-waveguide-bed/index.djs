// bg/s3d-waveguide-bed · Lumix geometric instruments, edition D.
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
  clear(#071014);
  let baseline = H * 3 / 5;
  let i = 0;
  while (i < 19) {
    let x = i * W / 19;
    let t = (i * 29 + ph * 360 / 256) % 360;
    let a = 3 + abs(int(sin(fix(t)) * (H / 4)));
    fill(x, baseline - a, 3, a, i % 4 == 0 ? #1f4856 : #19333a);
    fill(x, baseline + 2, 3, max(1,a / 2), #132127);
    fill(x, baseline - a, 3, 2, i % 4 == 0 ? #426d7e : #1f4856);
    i++;
  }
  fill(0, baseline, W, 1, #1f4856);
}
