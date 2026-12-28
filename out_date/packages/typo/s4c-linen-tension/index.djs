// typo/s4c-linen-tension · Chữ căng sợi lanh
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=5114;
let amplitude=6;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_linen_tension_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let mid=max(1,count-1);
    let v=i*2-mid;
    let edge=mid-abs(v);
    let strength=tri(q);
    glyph[i].x=bx[i]+muldiv(3*v*edge*amplitude,strength,60*mid*mid);
    i++;
  }
}
export function s4c_linen_tension_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_linen_tension_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
