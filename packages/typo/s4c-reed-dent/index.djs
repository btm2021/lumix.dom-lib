// typo/s4c-reed-dent · Răng lược chữ dệt
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=6935;
let amplitude=6;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_reed_dent_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let p=(q+i*7)%120;
    let comb=p<60 ? i%2 : 1-i%2;
    let z=tri(p);
    glyph[i].y=by[i]+muldiv(comb*amplitude,z,60);
    glyph[i].alpha=255-(comb==1?z/2:0);
    i++;
  }
}
export function s4c_reed_dent_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_reed_dent_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
