// typo/s4c-optical-double-weft · Chữ quang hai sợi ngang
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=4812;
let amplitude=5;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_optical_double_weft_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let u=tri((q+i*11)%120);
    let v=tri((q*2+i*5)%120);
    glyph[i].y=by[i]+muldiv(u-v,amplitude,60);
    glyph[i].color=u>v?#f3d5a2:#d7dded;
    i++;
  }
}
export function s4c_optical_double_weft_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_optical_double_weft_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
