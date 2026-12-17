// typo/s3c-ribbon-dip · Dòng chữ lượn lụa
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 5800;
let amplitude = 6;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_ribbon_dip_add(e: el) {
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
    let wave = (q + 128 - (i * 20) % 128) % 128;
    let val = max(0,pulse(wave)-40);
    glyph[i].y = by[i] + muldiv(amplitude,val,24);
    i++;
  }
}

export function s3c_ribbon_dip_setup(tempo: int, depthIn: int) {
  period = clamp(tempo, 3000, 12000);
  amplitude = clamp(depthIn, 2, 9);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_ribbon_dip_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
