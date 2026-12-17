// typo/s3c-proof-cursor · Con trỏ morasse
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 5300;
let amplitude = 3;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_proof_cursor_add(e: el) {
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
    let head = min(count-1, muldiv(q,count,128));
    let distance = (head - i + count) % count;
    glyph[i].color = distance == 0 ? #ffcd70 : distance == 1 ? #d7ac73 : #eadfd4;
    i++;
  }
}

export function s3c_proof_cursor_setup(tempo: int) {
  period = clamp(tempo, 3000, 12000);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_proof_cursor_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
