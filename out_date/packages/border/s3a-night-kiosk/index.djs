// border/s3a-night-kiosk: Beaded kiosk trim and short suspended accents in a shopfront silhouette; opaque canvas.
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
  fill(W / 18, 2, W * 8 / 9, 2, shade());
  fill(W / 9, H - 4, W * 7 / 9, 2, shade());
  let i = 0;
  while (i < 12) {
    let x = W / 11 + (i % 6) * W / 15;
    let y = i < 6 ? 5 : H - 8;
    let q = (P / 140 + i) % 9;
    fill(i < 6 ? x : W - x - 8, y, 6, q < 4 ? 3 : 2, q == 2 ? neon() : tint());
    i++;
  }
  fill(3, 5, 4, H / 3, tint());
  fill(W - 7, H - H / 3 - 5, 4, H / 3, tint());
}
