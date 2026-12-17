// typo/s3a-concourse-reveal, Two independent banks of station letters rise into view in a staggered order.
let ELS: el[20];
let BX: int[20];
let BY: int[20];
let n = 0;
let E = 0;
let P = 0;
let D = 7000;
let BASE: color = #74bcc5;
let ACC: color = #d2ffff;

function wave(a: int, strength: int): int {
  return int(sin(fix((a + 360) % 360)) * strength);
}
export function s3a_concourse_reveal_add(e: el) {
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
    let bank = i * 2 < n ? -1 : 1;
    let delay = abs(n - i * 2) * 220 / n;
    let rise = clamp((500 - abs(P - 500)) - delay, 0, 240);
    ELS[i].y = BY[i] + bank * (240-rise) * 8 / 240;
    ELS[i].alpha = 62 + rise * 193 / 240;
    i++;
  }
}
export function s3a_concourse_reveal_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_concourse_reveal_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
