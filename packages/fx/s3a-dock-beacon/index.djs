// fx/s3a-dock-beacon: An offset beam sweeps through two navigation housings with a slowly paced opposing marker.
let W = 192;
let H = 64;
let E = 0;
let P = 0;
let D = 5400;
let T = 0;

export function setup(w: int, h: int, palettev: int, period: time) {
  W = max(1, w);
  H = max(1, h);
  T = clamp(palettev, 0, 2);
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
}
export function step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  P = muldiv(E / 40, 40000, D);
}
function wave(a: int, strength: int): int {
  return int(sin(fix((a + 360) % 360)) * strength);
}
function beam(x1: int, y1: int, x2: int, y2: int, c: color) {
  let i = 0;
  while (i <= 15) {
    fill(x1 + (x2 - x1) * i / 15, y1 + (y2 - y1) * i / 15, 3, 2, c);
    i++;
  }
}
function dark(): color { return T == 1 ? #090706 : T == 2 ? #060618 : #040b13; }
function shade(): color { return T == 1 ? #352014 : T == 2 ? #1a2047 : #143042; }
function tint(): color { return T == 1 ? #ab5434 : T == 2 ? #555199 : #287d80; }
function neon(): color { return T == 1 ? #ffac55 : T == 2 ? #c598ff : #71e3da; }
function hot(): color { return T == 1 ? #ffe0a2 : T == 2 ? #e7d3ff : #cbfff4; }

export function paint() {
  clear(dark());
  let i = 0;
  while (i < 2) {
    let x = W / 4 + i * W / 2;
    let y = H / 2;
    fill(x - 14, y - 14, 29, 28, shade());
    fill(x - 10, y - 10, 21, 20, tint());
    let a = P * 360 / 1000 + i * 180;
    let xx = x + wave(a, W / 6);
    let yy = y + wave(a + 90, H / 4);
    beam(x, y, xx, yy, neon());
    fill(x - 3, y - 3, 6, 6, hot());
    fill(x - 12, y + 16, 24, 2, shade());
    i++;
  }
}
