// typo/s4c-felt-density-mark · Chữ mật độ nỉ
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=5570;
let amplitude=5;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_felt_density_mark_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let dens=tri((q+i*19)%120);
    glyph[i].alpha=175+muldiv(dens,70,60);
    glyph[i].color=dens>36 ? #ecd4ac : #c0bac9;
    i++;
  }
}
export function s4c_felt_density_mark_setup(tempo: int) {
  period=clamp(tempo,3200,14000); 
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_felt_density_mark_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
