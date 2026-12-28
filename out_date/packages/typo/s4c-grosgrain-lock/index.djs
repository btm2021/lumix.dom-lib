// typo/s4c-grosgrain-lock · Chữ khóa gân lụa
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=4507;
let amplitude=5;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_grosgrain_lock_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let k = (q/32+i)%3;
    let r = tri((q+i*13)%120);
    glyph[i].y=by[i]-(k==0?muldiv(amplitude,max(0,r-32),28):0);
    i++;
  }
}
export function s4c_grosgrain_lock_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_grosgrain_lock_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
