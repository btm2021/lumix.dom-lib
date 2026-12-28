// Lưới gió tủ rack
// Generated from authored standalone motion and geometry. Place this opaque canvas before text.
// Each primitive is clipped to an 8 px edge band to keep the interior free.
let W = 192;
let H = 64;
let theme = 0;
let cycle = 6800;
let elapsed = 0;
let ph = 0;

export function setup(w: int, h: int, palette: int, period: int) {
  W = w;
  H = h;
  theme = clamp(palette, 0, 3);
  cycle = clamp(period, 2800, 12000);
  elapsed = 0;
  ph = 0;
}
export function step(dt: time) {
  elapsed = (elapsed + clamp(int(dt), 0, 100)) % cycle;
  ph = muldiv(elapsed, 96, cycle);
}
function dim(): color {
  return theme == 0 ? #172b40 : theme == 1 ? #381523 : theme == 2 ? #23361b : #201d43;
}
function a(): color {
  return theme == 0 ? #39a5d9 : theme == 1 ? #ed5841 : theme == 2 ? #8bbc35 : #8965db;
}
function b(): color {
  return theme == 0 ? #c89743 : theme == 1 ? #c93e82 : theme == 2 ? #31ad8d : #547bc9;
}
function high(): color {
  return theme == 0 ? #a3edec : theme == 1 ? #f4bb70 : theme == 2 ? #e4e975 : #d6b2ed;
}
function tri(offset: int): int { return 48 - abs((ph + offset) % 96 - 48); }

function tt(x: int, y: int, ww: int, hh: int, c: color) {
  let x0 = max(0, x); let y0 = max(0, y);
  let x1 = min(W, x + ww); let y1 = min(8, y + hh);
  if (x1 <= x0 || y1 <= y0) { return; }
  fill(x0, y0, x1 - x0, y1 - y0, c);
}
function bb(x: int, y: int, ww: int, hh: int, c: color) {
  let x0 = max(0, x); let y0 = max(0, y);
  let x1 = min(W, x + ww); let y1 = min(8, y + hh);
  if (x1 <= x0 || y1 <= y0) { return; }
  fill(x0, H - y1, x1 - x0, y1 - y0, c);
}
function pair(x: int, y: int, ww: int, hh: int, c: color) {
  tt(x, y, ww, hh, c);
  bb(x, y, ww, hh, c);
}
function contra(x: int, y: int, ww: int, hh: int, c: color) {
  tt(x, y, ww, hh, c);
  bb(W - x - ww, y, ww, hh, c);
}
function ends(x: int, y: int, ww: int, hh: int, c: color) {
  let x0 = max(0, x); let y0 = max(0, y);
  let x1 = min(8, x + ww); let y1 = min(H, y + hh);
  if (x1 <= x0 || y1 <= y0) { return; }
  fill(x0, y0, x1 - x0, y1 - y0, c);
  fill(W - x1, y0, x1 - x0, y1 - y0, c);
}

export function paint() {
  if (W < 64 || H < 32) { return; }
  let span = W / 10;
  pair(0, 0, W, 1, dim());
  pair(0, 7, W, 1, dim());
  for (j in 0..10) {
    let x = j * span + 1;
    let q = tri(j * 7) / 16;
    contra(x, 1, max(3, span - 4), 2, dim());
    contra(x + 1, 3, max(3, span - 4), 2, q > 0 ? b() : dim());
    contra(x + 2, 5, max(3, span - 4), 2, q > 1 ? a() : dim());
    if (q == 3) { contra(x + 2, 5, max(2, span / 3), 1, high()); }
  }
  ends(2, H / 2 - 4, 4, 8, a());
  ends(3, H / 2 - 1, 2, 2, high());
}
