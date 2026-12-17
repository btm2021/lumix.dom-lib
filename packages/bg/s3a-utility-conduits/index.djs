// bg/s3a-utility-conduits: Elbow conduits and soft tracer motion across a closed utility cabinet; opaque canvas.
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
  fill(5, 4, W - 10, H - 8, #0f1c25);
  let i = 0;
  while (i < 5) {
    let xa = (i + 1) * W / 9;
    let xb = (i + 4) * W / 10;
    let yy = H / 5 + i * H / 8;
    fill(xa, yy, max(1,xb - xa), 3, shade());
    fill(xb, yy, 3, H / 6 + i % 2 * 3, tint());
    fill(xa - 2, yy - 1, 5, 5, #435068);
    let p = ((P + i * 175) % 1000) * max(1,xb - xa) / 1000;
    fill(xa + p, yy, 3, 3, #609598);
    i++;
  }
  fill(W / 12, 1, 4, H - 2, #142934);
  fill(W * 10 / 12, 1, 4, H - 2, #142934);
}
