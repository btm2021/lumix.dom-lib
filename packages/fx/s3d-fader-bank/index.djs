// fx/s3d-fader-bank · Lumix geometric instruments, edition D.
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
  clear(#100f0d);
  let i = 0;
  while (i < 5) {
    let x = (i + 1) * W / 6;
    let y0 = H * 5 / 16;
    let h = H * 7 / 16;
    let theta = (ph * 360 / 256 + 57 * i) % 360;
    let fader = (h + int(sin(fix(theta)) * (h - 3))) / 2;
    fill(x,y0,2,h,#302722);
    let t = 0;
    while (t < 5) {
      fill(x - 5,y0 + t * h / 5,3,1,#644b31);
      t++;
    }
    fill(x - 4,y0 + fader,10,4,i % 2 == 0 ? #ffc889 : #b78450);
    fill(x + 2,y0 + fader + 1,2,2,#100f0d);
    i++;
  }
}
