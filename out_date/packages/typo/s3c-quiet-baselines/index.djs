// typo/s3c-quiet-baselines · Đường chân chữ đan
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 7400;
let amplitude = 5;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_quiet_baselines_add(e: el) {
  if (count >= 24) { return; }
  glyph[count] = e;
  bx[count] = e.x;
  by[count] = e.y;
  count++;
}

function apply(q: int) {
  if (count == 0) { return; }
  let i = 0;
  while (i < count) {
    let p = max(0,pulse(q)-20);
    let sg = i % 2 == 0 ? 1 : -1;
    glyph[i].y = by[i] + muldiv(sg * amplitude,p,44);
    i++;
  }
}

export function s3c_quiet_baselines_setup(tempo: int, depthIn: int) {
  period = clamp(tempo, 3000, 12000);
  amplitude = clamp(depthIn, 2, 9);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_quiet_baselines_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
