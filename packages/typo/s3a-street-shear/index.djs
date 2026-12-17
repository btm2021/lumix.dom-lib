// typo/s3a-street-shear, A short horizontal shear follows the title across a street-sign baseline.
let ELS: el[20];
let BX: int[20];
let BY: int[20];
let n = 0;
let E = 0;
let P = 0;
let D = 7000;
let BASE: color = #b3aa77;
let ACC: color = #fff2ad;

function wave(a: int, strength: int): int {
  return int(sin(fix((a + 360) % 360)) * strength);
}
export function s3a_street_shear_add(e: el) {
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
    let q = P * (n + 6) / 1000 - i - 3;
    let v = max(0, 3 - abs(q)) * (i == 0 || i == n-1 ? 0 : 2);
    ELS[i].x = BX[i] + (q < 0 ? -v : v);
    ELS[i].y = BY[i] - v / 2;
    ELS[i].color = mix(BASE, ACC, fix(v) / 6);
    i++;
  }
}
export function s3a_street_shear_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_street_shear_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
