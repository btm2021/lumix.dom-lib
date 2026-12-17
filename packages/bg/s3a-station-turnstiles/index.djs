// bg/s3a-station-turnstiles: Turnstile housings and a restrained, staggered sequence of entry indicators; opaque canvas.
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
  fill(0, H * 3 / 5, W, H * 2 / 5, #141c29);
  let i = 0;
  while (i < 8) {
    let x = i * W / 8 + W / 20;
    let y = H * 3 / 8 + (i % 2) * 4;
    let enabled = (P / 125 + i) % 8 < 2;
    fill(x - 4, y, 9, H * 2 / 5, shade());
    fill(x - 4, y, 9, 3, tint());
    fill(x - 2, y + 4, 5, 3, enabled ? #7bafa0 : #4e393c);
    let dir = (P / 125 + i) % 4;
    fill(x + 1, y + 10, dir > 1 ? 9 : 5, 2, #34526a);
    fill(x - 6, H - 10, W / 10, 2, shade());
    i++;
  }
  fill(0, 7, W, 2, shade());
}
