// fx/s3a-subway-door: Opposed subway doors reveal a lit tunnel in the central strip; opaque canvas.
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
  let cy = H / 2;
  let cx = W / 2;
  let k = 120 - abs(P - 500) * 240 / 500;
  let gap = max(0,k) * W / 680;
  fill(cx - W / 4, 8, W / 2, H - 16, shade());
  fill(cx - gap, 11, gap * 2 + 1, H - 22, tint());
  fill(cx - gap, cy + 4, gap * 2 + 1, 3, neon());
  fill(cx - W / 3 - gap, 11, W / 3, H - 22, #263f56);
  fill(cx + gap, 11, W / 3, H - 22, #263f56);
  fill(cx - gap - 4, 11, 3, H - 22, neon());
  fill(cx + gap + 1, 11, 3, H - 22, neon());
  fill(cx - W / 4 - gap, cy - 9, W / 7, 13, #5e7e93);
  fill(cx + W / 10 + gap, cy - 9, W / 7, 13, #5e7e93);
}
