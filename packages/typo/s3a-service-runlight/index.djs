// typo/s3a-service-runlight, A two-part service indicator trades color between alternating letters with soft transitions.
let ELS: el[20];
let BX: int[20];
let BY: int[20];
let n = 0;
let E = 0;
let P = 0;
let D = 7000;
let BASE: color = #a78ecd;
let ACC: color = #dfceff;

function wave(a: int, strength: int): int {
  return int(sin(fix((a + 360) % 360)) * strength);
}
export function s3a_service_runlight_add(e: el) {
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
    let a = P * 360 / 1000 + i * 154;
    let g = 128 + wave(a, 115);
    ELS[i].color = mix(BASE, ACC, fix(g) / 256);
    ELS[i].alpha = 210 + g / 6;
    i++;
  }
}
export function s3a_service_runlight_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_service_runlight_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
