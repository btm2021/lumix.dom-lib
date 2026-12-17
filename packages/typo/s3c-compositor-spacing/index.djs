// typo/s3c-compositor-spacing · Căn chữ máy sắp
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 4600;
let amplitude = 5;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_compositor_spacing_add(e: el) {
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
    let side = 2 * i + 1 - count;
    glyph[i].x = bx[i] + muldiv(side * amplitude, pulse(q), max(1,count) * 64);
    i++;
  }
}

export function s3c_compositor_spacing_setup(tempo: int, depthIn: int) {
  period = clamp(tempo, 3000, 12000);
  amplitude = clamp(depthIn, 2, 9);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_compositor_spacing_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
