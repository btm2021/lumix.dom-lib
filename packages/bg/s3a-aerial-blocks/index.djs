// bg/s3a-aerial-blocks: Rooftop blocks with moving traffic in orthogonal alleys; opaque background.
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
  clear(#0b151e);
  fill(0, H * 2 / 5 - 3, W, 6, shade());
  fill(0, H * 3 / 4 - 4, W, 7, #1b202a);
  let i = 0;
  while (i < 6) {
    let x = i * W / 6;
    let a = x + 4;
    fill(x, 0, 3, H, #43455a);
    fill(a, 3, W / 6 - 7, H * 2 / 5 - 9, #1c2732);
    fill(a + 4, 6, W / 6 - 15, 7 + i % 2 * 4, shade());
    fill(a, H * 2 / 5 + 6, W / 6 - 7, H / 4 - 6, #202332);
    fill(a + 4, H * 3 / 4 + 5, W / 6 - 13, H / 4 - 9, #182736);
    if ((P / 100 + i) % 3 == 0) {
      fill(a + 6, H / 2, 5, 2, tint());
    }
    i++;
  }
  fill(P * W / 1000, H * 2 / 5 - 1, 8, 2, tint());
  fill(W - P * W / 1000, H * 3 / 4 - 1, 8, 2, #a77b4a);
}
