// fx/s3a-elevator-meter: A car moves between floors while its nearest call indicator remains active; opaque panel.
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
  let x = W / 2;
  let span = H - 18;
  let k = 500 - abs(P - 500);
  let y = H - 10 - k * span / 500;
  fill(x - 5, 2, 2, H - 4, shade());
  fill(x + 5, 2, 2, H - 4, shade());
  let i = 0;
  while (i < 6) {
    let yy = 6 + i * (H - 12) / 5;
    fill(x - W / 6, yy, W / 11, 2, abs(y - yy) < 6 ? neon() : shade());
    fill(x + W / 13, yy, W / 11, 2, abs(y - yy) < 6 ? tint() : shade());
    i++;
  }
  fill(x - 10, y - 5, 21, 10, tint());
  fill(x - 7, y - 3, 15, 2, hot());
  fill(x - 2, y, 2, 4, dark());
}
