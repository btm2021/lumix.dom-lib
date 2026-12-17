// typo/s4c-brocade-flying-end · Chữ mép gấm chuyển nhịp
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=7391;
let amplitude=5;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_brocade_flying_end_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let t=tri(q);
    let v=muldiv(t*t,amplitude,3600);
    glyph[i].y=by[i]+(i==0?-v:(i==count-1?v:0));
    glyph[i].color=i==0||i==count-1?#edd2a4:#e0c9c1;
    i++;
  }
}
export function s4c_brocade_flying_end_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_brocade_flying_end_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
