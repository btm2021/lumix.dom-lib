// Mảng men ghép
// Viền tối đa 8 px mỗi cạnh; canvas đục đặt trước nội dung.
let W = 192;
let H = 64;
let theme = 3;
let cycle = 8300;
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
  return theme == 0 ? #2d261d : theme == 1 ? #331e24 : theme == 2 ? #272b27 : #26263f;
}
function a(): color {
  return theme == 0 ? #cca16b : theme == 1 ? #b95460 : theme == 2 ? #abb8a4 : #9785c1;
}
function b(): color {
  return theme == 0 ? #83653e : theme == 1 ? #95647c : theme == 2 ? #7b8e80 : #6c78ab;
}
function high(): color {
  return theme == 0 ? #f6db9e : theme == 1 ? #edb99a : theme == 2 ? #e6e9cb : #c9cdeb;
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
  let span = W / 8;
  for(j in 0..8){
    let x = j * span + 1;
    let q = (ph / 12 + j) % 8;
    contra(x, 2, 2, 4, q == 0 ? high() : b());
    contra(x + 3, 1, max(1, span - 6), 6, q < 3 ? a() : dim());
    contra(x + span - 2, 3, 2, 4, q == 2 ? high() : b());
    if (q == 1) { contra(x + 4, 2, max(1, span - 8), 1, high()); }
  }
}
