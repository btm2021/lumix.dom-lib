// typo/s3c-two-column-snap · Cột chữ khóa nhịp
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count = 0;
let cursor = 0;
let phase = -1;
let period = 7200;
let amplitude = 5;

function pulse(p: int): int { return 64 - abs(p - 64); }

export function s3c_two_column_snap_add(e: el) {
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
    let left = 2*i<count;
    let v = pulse((q+(left?0:44))%128);
    glyph[i].y = by[i] + muldiv(amplitude,(left?-1:1)*max(0,v-18),46);
    glyph[i].alpha = 255-v*2;
    i++;
  }
}

export function s3c_two_column_snap_setup(tempo: int, depthIn: int) {
  period = clamp(tempo, 3000, 12000);
  amplitude = clamp(depthIn, 2, 9);
  cursor = 0;
  phase = 0;
  apply(0);
}

export function s3c_two_column_snap_step(dt: time) {
  cursor = (cursor + clamp(int(dt),0,100)) % period;
  let next = muldiv(cursor, 128, period);
  if (next != phase) { phase = next; apply(phase); }
}
