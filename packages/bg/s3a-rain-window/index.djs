// bg/s3a-rain-window: Rain beads fall past the angled reflections in a dark train window; opaque canvas.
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
  fill(0, H * 3 / 5, W, H * 2 / 5, #0b1c27);
  let i = 0;
  while (i < 5) {
    let x = i * W / 5;
    fill(x, 0, 3, H, #173142);
    fill(x + 5, 4, W / 5 - 10, 2, shade());
    fill(x + 4, H - 7, W / 5 - 8, 2, shade());
    beam(x + 5, H - 11, x + W / 5 - 5, 11, #152935);
    let j = 0;
    while (j < 4) {
      let yy = (H * (P * (j + 2) + i * 171 + j * 237) / 1000) % H;
      let xx = x + 7 + (W / 5 - 12) * j / 4;
      fill(xx, yy, 2, 5 + j % 3, tint());
      fill(xx, yy + 4 + j % 3, 2, 2, #6596a0);
      j++;
    }
    i++;
  }
}
