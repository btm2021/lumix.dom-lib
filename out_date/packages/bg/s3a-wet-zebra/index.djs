// bg/s3a-wet-zebra: Oblique road crosswalk stripes with restrained moving reflections; opaque canvas.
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
  fill(0, H / 2, W, H - H / 2, #121822);
  let i = 0;
  while (i < 12) {
    let x0 = (i * 2 + 1) * W / 24;
    let j = 0;
    while (j < 7) {
      let y = H / 2 + j * H / 13;
      let xx = x0 + (x0 - W / 2) * j / 24;
      fill(xx - 2 - j / 2, y, 3 + j, 2 + j / 3, shade());
      j++;
    }
    let tw = (P / 130 + i + 2) % 8;
    if (tw < 4) { fill(x0 - 2, H - 7 - tw, tw + 1, 3, tint()); }
    i++;
  }
  fill(0, H / 2 - 2, W, 2, #314047);
}
