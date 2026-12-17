// typo/s3a-twin-arrival, Two traveling light accents approach the midpoint from opposite sides.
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
export function s3a_twin_arrival_add(e: el) {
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
    let q = abs(n - 1 - 2 * i);
    let v = max(0, 200 - abs(q * 640 / n - P) * 2);
    ELS[i].alpha = 145 + v * 110 / 200;
    ELS[i].x = BX[i] + (i * 2 < n ? 1 : -1) * v / 75;
    ELS[i].color = mix(BASE, ACC, fix(v) / 200);
    i++;
  }
}
export function s3a_twin_arrival_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_twin_arrival_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
