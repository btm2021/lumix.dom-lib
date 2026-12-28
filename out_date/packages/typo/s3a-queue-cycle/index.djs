// typo/s3a-queue-cycle, Letters take short turns moving onto a queue line while neighbors stay readable.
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
export function s3a_queue_cycle_add(e: el) {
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
    let lead = P * n / 1000;
    let delay = (i - lead + n) % n;
    let v = delay == 0 ? 6 : delay == 1 || delay == n-1 ? 3 : 0;
    ELS[i].y = BY[i] - v;
    ELS[i].color = mix(BASE, ACC, fix(v) / 6);
    i++;
  }
}
export function s3a_queue_cycle_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_queue_cycle_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
