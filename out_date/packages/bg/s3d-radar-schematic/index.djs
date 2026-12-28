// bg/s3d-radar-schematic · Lumix geometric instruments, edition D.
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
  clear(#020e0e);
  let cx = W * 4 / 5;
  let cy = H / 2;
  let rad = min(H / 2 - 2, W / 6);
  fill(cx - rad, cy, rad * 2, 1, #092421);
  fill(cx, cy - rad, 1, rad * 2, #092421);
  let i = 0;
  while (i < 20) {
    let theta = i * 18;
    let sx = cos(fix(theta));
    let sy = sin(fix(theta));
    fill(cx + int(sx * rad), cy + int(sy * rad), 2, 2, #153e34);
    if (i % 2 == 0) {
      fill(cx + int(sx * (rad / 2)), cy + int(sy * (rad / 2)), 2, 2, #092421);
    }
    i++;
  }
  let ang = ph * 360 / 256;
  let ux = cos(fix(ang));
  let uy = sin(fix(ang));
  let j = 1;
  while (j <= 8) {
    let r = j * rad / 8;
    fill(cx + int(ux * r), cy + int(uy * r), 2, 2, j >= 7 ? #3d8961 : #1f5743);
    j++;
  }
}
