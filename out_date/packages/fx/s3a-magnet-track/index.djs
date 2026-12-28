// fx/s3a-magnet-track: A three-node carriage changes lanes as it reaches each magnetic transfer point; opaque canvas.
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
  let x0 = W / 8;
  let span = W * 3 / 4;
  let a = H / 3;
  let b = H * 2 / 3;
  fill(x0, a, span, 2, shade());
  fill(x0, b, span, 2, shade());
  beam(x0 + span / 3, a, x0 + span * 2 / 3, b, tint());
  beam(x0 + 4, b, x0 + span / 3, a, shade());
  let u = P < 500 ? P * 2 : (1000 - P) * 2;
  let x = x0 + u * span / 1000;
  let y = a + clamp(u - 332, 0, 336) * (b - a) / 336;
  fill(x - 10, y - 2, 19, 6, tint());
  fill(x - 5, y - 1, 12, 4, neon());
  fill(x + 5, y, 3, 2, hot());
  let i = 0;
  while (i < 3) {
    let xx = x0 + span * i / 2;
    fill(xx, i == 2 ? b : a, 5, 5, #648194);
    i++;
  }
}
