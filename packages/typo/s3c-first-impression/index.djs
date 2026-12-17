// typo/s3c-first-impression · Ấn tượng con chữ đầu
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 6500;
let amplitude = 6;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_first_impression_add(e: el) {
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
    let dp = muldiv(amplitude,pulse(q),64);
    if (i == 0) {
      glyph[i].y = by[i]-dp;
      glyph[i].color = pulse(q) > 32 ? #f8d793 : #ead9bc;
    } else {
      glyph[i].y = by[i]+(i < 3 ? dp/3 : 0);
    }
    i++;
  }
}

export function s3c_first_impression_setup(tempo: int, depthIn: int) {
  period = clamp(tempo, 3000, 12000);
  amplitude = clamp(depthIn, 2, 9);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_first_impression_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
