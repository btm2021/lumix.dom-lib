// border/s3a-conduit-corners: Ordered conduit elbows with terminal lights changing only near the corner; opaque canvas.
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
  fill(8, 3, W - 16, 2, shade());
  fill(8, H - 5, W - 16, 2, shade());
  let i = 0;
  while (i < 4) {
    let side = i % 2 == 0;
    let top = i < 2;
    let x = side ? 4 : W - 6;
    let y = top ? 5 : H - 12;
    fill(x, y, 2, 7, tint());
    fill(side ? 6 : W - 17, top ? 7 : H - 9, 11, 2, shade());
    let n = (P / 125 + i * 2) % 8;
    let d = n < 4 ? n : 7 - n;
    fill(side ? 8 + d * 3 : W - 12 - d * 3, top ? 2 : H - 5, 4, 3, neon());
    i++;
  }
}
