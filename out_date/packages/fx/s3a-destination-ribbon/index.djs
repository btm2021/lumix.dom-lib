// fx/s3a-destination-ribbon: Two sections of a destination placard flip at separate times; opaque canvas.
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
  let n = 2;
  let i = 0;
  while (i < n) {
    let x = W / 7 + i * W * 5 / 14;
    let y = H / 2;
    let p = (P + i * 150) % 500;
    let hh = 2 + abs(250 - p) * (H / 3 - 2) / 250;
    fill(x, y - H / 3, W / 3, H * 2 / 3, #22334a);
    fill(x + 4, y - hh, W / 3 - 8, hh * 2, P < 500 ? tint() : shade());
    fill(x + 2, y, W / 3 - 4, 2, neon());
    i++;
  }
  text(W / 4, H / 2 + 4, P < 500 ? "A1" : "B4", hot());
  text(W * 3 / 5, H / 2 + 4, P < 500 ? "24" : "06", hot());
}
