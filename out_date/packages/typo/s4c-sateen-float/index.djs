// typo/s4c-sateen-float · Chữ sợi nổi sateen
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=6328;
let amplitude=5;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_sateen_float_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let cursor=muldiv(q,max(1,count),120);
    let shift=(i-cursor+count)%count;
    glyph[i].y=by[i]-(shift<3?muldiv(amplitude,max(0,3-shift),4):0);
    glyph[i].color=shift<3?#f0c897:#d8d5e1;
    i++;
  }
}
export function s4c_sateen_float_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_sateen_float_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
