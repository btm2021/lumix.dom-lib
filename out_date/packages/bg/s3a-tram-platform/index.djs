// bg/s3a-tram-platform: A dim platform with rails and a passing lit tram silhouette; opaque canvas.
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
  fill(0, H / 7, W, 3, tint());
  fill(0, H / 2, W, H / 2, #151827);
  let p = (W + W / 2) * P / 1000 - W / 2;
  fill(p, H / 4, W / 2 - 1, H / 3, shade());
  let i = 0;
  while (i < 7) {
    fill(p + 5 + i * W / 15, H / 3, max(1,W / 17 - 2), H / 7, tint());
    fill(i * W / 6, H / 7 + 3, 3, H / 2, #263c42);
    fill(i * W / 6, H * 3 / 4, 8, 3, #374554);
    i++;
  }
  fill(0, H * 5 / 8, W, 3, #54452e);
  fill(0, H * 7 / 8, W, 2, #314153);
  fill(0, H - 3, W, 2, #243043);
}
