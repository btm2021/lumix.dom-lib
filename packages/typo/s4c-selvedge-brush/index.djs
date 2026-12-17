// typo/s4c-selvedge-brush · Chữ mép vải chải
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=8149;
let amplitude=5;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_selvedge_brush_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let edge=min(i,count-i-1);
    let f=tri((q+edge*11)%120);
    glyph[i].alpha=255-muldiv(max(0,4-edge)*(amplitude+5),f,60);
    glyph[i].color=edge==0?#ba9c86:#eee2d2;
    i++;
  }
}
export function s4c_selvedge_brush_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_selvedge_brush_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
