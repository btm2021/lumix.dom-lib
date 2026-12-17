// typo/s4c-shuttle-turning · Chữ vòng con thoi
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=5721;
let amplitude=4;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_shuttle_turning_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let p=(q+i*9)%120;
    let x=tri(p)-30;
    let y=tri((p+30)%120)-30;
    glyph[i].x=bx[i]+muldiv(x,amplitude,60);
    glyph[i].y=by[i]+muldiv(y,amplitude,42);
    i++;
  }
}
export function s4c_shuttle_turning_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_shuttle_turning_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
