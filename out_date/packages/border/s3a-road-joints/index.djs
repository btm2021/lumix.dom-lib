// border/s3a-road-joints: Stepped highway joints form a restrained broken seam on the frame; opaque canvas.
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
  while (i < 12) {
    let x = i * W / 12;
    let a = (i * 2 + P / 100) % 4;
    let q = a < 3 ? a : 3 - a;
    fill(x, 2 + i % 2 * 3, W / 12 - 3, 2, shade());
    fill(x, H - 4 - (i + 1) % 2 * 3, W / 12 - 3, 2, shade());
    fill(x + q, 3 + i % 2 * 3, 5, 2, tint());
    fill(x + 8 - q, H - 5 - (i + 1) % 2 * 3, 5, 2, i % 3 == a ? neon() : tint());
    i++;
  }
}
