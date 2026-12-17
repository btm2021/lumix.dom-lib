// typo/s3a-wayfinding-snap, Each wayfinding glyph settles through a small visible overshoot rather than blinking.
let ELS: el[20];
let BX: int[20];
let BY: int[20];
let n = 0;
let E = 0;
let P = 0;
let D = 7000;
let BASE: color = #7dc6a4;
let ACC: color = #caf5df;

function wave(a: int, strength: int): int {
  return int(sin(fix((a + 360) % 360)) * strength);
}
export function s3a_wayfinding_snap_add(e: el) {
  if (n >= 20) { return; }
  ELS[n] = e;
  BX[n] = e.x;
  BY[n] = e.y;
  n++;
}
function repaint() {
  if (n == 0) { return; }
  let i = 0;
  while (i < n) {
    let q = (P + 1000 - i * 35) % 1000;
    let v = q < 280 ? (280 - q) * 8 / 280 : q < 450 ? wave((q - 280) * 180 / 170, 3) : 0;
    ELS[i].x = BX[i] + (i % 2 == 0 ? v : -v);
    ELS[i].alpha = 255 - max(0,180 - q) * 145 / 180;
    i++;
  }
}
export function s3a_wayfinding_snap_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_wayfinding_snap_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
