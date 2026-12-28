// bg/s3a-canal-reflections: Blocky municipal lights reflected in softly displaced rows of water; opaque background.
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
  fill(0, H / 2, W, H - H / 2, #0b1929);
  let i = 0;
  while (i < 9) {
    let x = i * W / 9;
    let hh = H / 11 + (i * 11 % 9);
    fill(x + 2, H / 2 - hh, max(1,W / 9 - 3), hh, shade());
    fill(x + 6, H / 2 - 4, 3, 2, #95734c);
    let j = 0;
    while (j < 5) {
      let d = wave(P * 360 / 1000 + i * 37 + j * 23, 2 + j);
      fill(x + W / 16 + d, H / 2 + 4 + j * H / 14, 4 + (3 - j) / 2, 2, j < 2 ? tint() : shade());
      j++;
    }
    i++;
  }
  fill(0, H / 2, W, 1, #376081);
}
