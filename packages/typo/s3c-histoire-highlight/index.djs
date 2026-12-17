// typo/s3c-histoire-highlight · Tô sáng mục lục
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 5100;
let amplitude = 3;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_histoire_highlight_add(e: el) {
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
    let part = i * 3 / count;
    let lead = q * 3 / 128;
    let link = (part + 3 - lead) % 3;
    glyph[i].alpha = link == 0 ? 255 : link == 1 ? 180 : 213;
    glyph[i].color = link == 0 ? #f8d289 : #d9e5d7;
    i++;
  }
}

export function s3c_histoire_highlight_setup(tempo: int) {
  period = clamp(tempo, 3000, 12000);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_histoire_highlight_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
