// typo/s3a-platform-switch, Alternating sign banks switch emphasis from the first route to the second route.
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
export function s3a_platform_switch_add(e: el) {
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
    let side = i < (n + 1) / 2;
    let sel = (P < 500) == side;
    let bump = 200 - abs(((P + (side ? 0 : 500)) % 1000) - 250);
    ELS[i].y = BY[i] - (sel ? clamp(bump,0,200) * 6 / 200 : 0);
    ELS[i].alpha = sel ? 255 : 150;
    ELS[i].color = mix(BASE, ACC, sel ? fix(1) : fix(0));
    i++;
  }
}
export function s3a_platform_switch_setup(base: color, accent: color, period: time) {
  BASE = base;
  ACC = accent;
  D = clamp(int(period), 3600, 12000);
  E = 0;
  P = 0;
  repaint();
}
export function s3a_platform_switch_step(dt: time) {
  E = (E + clamp(int(dt), 0, 100)) % D;
  let a = muldiv(E, 1000, D);
  if (a / 8 != P / 8) {
    P = a;
    repaint();
  }
}
