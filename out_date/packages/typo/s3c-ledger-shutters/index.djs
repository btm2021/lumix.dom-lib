// typo/s3c-ledger-shutters · Cửa chớp sổ cái
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 6700;
let amplitude = 4;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_ledger_shutters_add(e: el) {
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
    let p = (q + (i % 2) * 64) % 128;
    glyph[i].alpha = 255 - muldiv(pulse(p),80+amplitude*5,64);
    glyph[i].color = i % 2 == 0 ? #e4d9bd : #c8d7cf;
    i++;
  }
}

export function s3c_ledger_shutters_setup(tempo: int, depthIn: int) {
  period = clamp(tempo, 3000, 12000);
  amplitude = clamp(depthIn, 2, 9);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_ledger_shutters_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
