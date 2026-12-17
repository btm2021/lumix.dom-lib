// typo/s3a-ink-sweep, A scanner highlight travels along lettering and leaves newly lit characters behind it.
let ELS: el[20];
let BX: int[20];
let BY: int[20];
let n = 0;
let E = 0;
let P = 0;
let D = 7000;
let BASE: color = #d9874e;
let ACC: color = #ffd59a;

function wave(a: int, strength: int): int {
  return int(sin(fix((a + 360) % 360)) * strength);
}
export function s3a_ink_sweep_add(e: el) {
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
    let q = (P * (n + 5) / 1000) - i;
    let strength = q > 1 ? 165 : q == 1 ? 240 : q == 0 ? 256 : 45;
    ELS[i].color = mix(BASE, ACC, fix(strength) / 256);
    ELS[i].alpha = q < 0 ? 110 : 255;
    i++;
  }
}
export function s3a_ink_sweep_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_ink_sweep_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
