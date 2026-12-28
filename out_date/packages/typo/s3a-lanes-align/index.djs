// typo/s3a-lanes-align, A split title converges from two shallow diagonal lanes and holds in alignment.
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
export function s3a_lanes_align_add(e: el) {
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
    let q = clamp(600 - 2 * abs(P - 520), 0, 300);
    let side = i < n/2 ? -1 : 1;
    ELS[i].x = BX[i] + side * (300 - q) * 8 / 300;
    ELS[i].y = BY[i] + side * (300 - q) * 5 / 300;
    ELS[i].alpha = 120 + q * 135 / 300;
    i++;
  }
}
export function s3a_lanes_align_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_lanes_align_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
