// bg/s3a-rooftop-tanks: Two rooftop water towers and a rotating edge beacon over a stepped skyline; opaque canvas.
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
  clear(#11182a);
  fill(0, H / 2, W, H / 2, #0b121f);
  let i = 0;
  while (i < 11) {
    let x = i * W / 11;
    let y = H * 3 / 5 + (i * 5 % 9);
    fill(x, y, max(1,W / 11 - 1), H - y, shade());
    fill(x + 3, y - 2, max(1,W / 11 - 5), 2, #354053);
    i++;
  }
  let j = 0;
  while (j < 2) {
    let x = W / 5 + j * W * 3 / 5;
    fill(x - 8, H / 2 - 11, 16, 10, shade());
    fill(x - 10, H / 2 - 9, 20, 3, tint());
    fill(x - 6, H / 2 - 1, 2, 9, shade());
    fill(x + 4, H / 2 - 1, 2, 9, shade());
    j++;
  }
  let b = wave(P * 360 / 1000, W / 9);
  let x = W * 4 / 5 + b;
  beam(W * 4 / 5, H / 2 - 13, x, H / 2 - 19, #40486a);
  fill(x - 1, H / 2 - 19, 3, 2, tint());
}
