// typo/s4c-batik-dye-window · Chữ loang màu batik
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=3900;
let amplitude=4;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_batik_dye_window_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let p=(q+7*i)%120;
    glyph[i].color=p<24?#e9b477:p<58?#9ac5cd:#eae2d6;
    glyph[i].alpha=235+abs(p-60)/3;
    i++;
  }
}
export function s4c_batik_dye_window_setup(tempo: int) {
  period=clamp(tempo,3200,14000); 
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_batik_dye_window_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
