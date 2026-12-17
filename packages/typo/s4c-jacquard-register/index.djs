// typo/s4c-jacquard-register · Chữ dệt jacquard
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=4356;
let amplitude=6;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_jacquard_register_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let band=(i+i/2+q/28)%3;
    glyph[i].x=bx[i]+(band==1?amplitude/3:0);
    glyph[i].y=by[i]-(band==2?amplitude/2:0);
    glyph[i].alpha=band==0?168:band==1?220:255;
    i++;
  }
}
export function s4c_jacquard_register_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_jacquard_register_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
