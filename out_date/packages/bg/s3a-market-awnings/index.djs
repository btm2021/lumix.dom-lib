// bg/s3a-market-awnings: Late-night storefront awnings with slow individual sign light changes; opaque background.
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
  clear(#131320);
  fill(0, H * 2 / 3, W, H / 3, #1a1521);
  let i = 0;
  while (i < 6) {
    let x = i * W / 6;
    let y = H / 3 + (i % 3) * 2;
    fill(x + 2, y + 8, W / 6 - 3, H / 2, #261c28);
    fill(x + 6, y + 13, W / 6 - 11, H / 5, shade());
    let j = 0;
    while (j < 5) {
      fill(x + j * W / 31, y, max(1,W / 32), 8, j % 2 == 0 ? #5b3442 : #303641);
      j++;
    }
    fill(x + 5, y - 6, W / 6 - 12, 2, (P / 166 + i) % 6 == 0 ? tint() : #523845);
    fill(x + 1, H - 7, W / 6 - 4, 2, #302831);
    i++;
  }
}
