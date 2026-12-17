// fx/s3a-map-unfold: Four ruled map panels unfold around alternating hinges; opaque canvas.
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
  let x0 = W / 6;
  let span = W * 2 / 3;
  let i = 0;
  while (i < 4) {
    let q = 500 - abs(P - 500);
    let widthv = 3 + clamp(q - i * 49, 0, 350) * span / 1500;
    let x = x0 + i * span / 4;
    let y = H / 4 + (i % 2) * H / 14;
    let edge = i % 2 == 0 ? x : x + span / 4 - widthv;
    fill(edge, y, widthv, H / 2, i % 2 == 0 ? tint() : shade());
    fill(edge, y, widthv, 2, neon());
    fill(x, y + H / 6, 2, H / 3, #657e89);
    if (widthv > 9) {
      fill(edge + 2, y + 8, widthv - 4, 2, shade());
      fill(edge + 3, y + 16, 5, 2, hot());
    }
    i++;
  }
}
