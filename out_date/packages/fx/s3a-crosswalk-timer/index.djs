// fx/s3a-crosswalk-timer: A pedestrian countdown separates the crossing and wait phases with a segment strip; opaque canvas.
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
  let y = H / 2;
  let n = 10 - (P / 50) % 10;
  let walk = P < 500;
  let c = walk ? #71e0b0 : #ffa751;
  fill(x - 21, y - 20, 42, 38, shade());
  fill(x - 18, y - 17, 36, 31, dark());
  let i = 0;
  while (i < 10) {
    fill(W / 5 + i * W * 3 / 50, H - 10, max(1,W / 22), 3, i < n ? c : shade());
    i++;
  }
  if (walk) {
    fill(x - 12, y - 10, 4, 5, c);
    beam(x - 11, y - 4, x - 6, y + 3, c);
    fill(x - 14, y + 3, 2, 6, c);
  } else {
    fill(x - 13, y - 9, 7, 7, c);
    fill(x - 12, y - 2, 5, 7, c);
  }
  text(x + 1, y - 2, pad(n,2), walk ? #71e0b0 : #ffa751);
}
