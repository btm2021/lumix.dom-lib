// typo/s3a-elevator-flaps, Alternating high and low display slots flip to a common baseline with a brief hold.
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
export function s3a_elevator_flaps_add(e: el) {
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
    let q = (P + i * 61) % 1000;
    let flap = max(0, abs(q - 500) - 225) / 41;
    ELS[i].y = BY[i] + (i % 2 == 0 ? flap : -flap);
    ELS[i].alpha = 255 - flap * 16;
    ELS[i].color = mix(BASE, ACC, fix(7 - flap) / 7);
    i++;
  }
}
export function s3a_elevator_flaps_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_elevator_flaps_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
