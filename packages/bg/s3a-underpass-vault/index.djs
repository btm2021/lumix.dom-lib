// bg/s3a-underpass-vault: Nested underpass arches with a slow sequence of ceiling luminaires; opaque canvas.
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
  let i = 0;
  while (i < 7) {
    let m = (i + 1) * W / 16;
    let q = i * H / 21;
    let h = H * 4 / 5 - q;
    fill(m, q + 5, 3, h, shade());
    fill(W - m - 3, q + 5, 3, h, shade());
    fill(m + 4, q + 2, max(1,W - 2 * m - 8), 2, #25384a);
    fill(m + 8, q, max(1,W / 20), 2, (P / 143 + i) % 7 == 0 ? tint() : shade());
    fill(W - m - W / 20 - 8, q, max(1,W / 20), 2, #253346);
    i++;
  }
  fill(0, H - 8, W, 6, #111e2c);
  beam(W / 5, H - 4, W / 2 - 4, H * 3 / 5, #25354b);
  beam(W * 4 / 5, H - 4, W / 2 + 4, H * 3 / 5, #25354b);
}
