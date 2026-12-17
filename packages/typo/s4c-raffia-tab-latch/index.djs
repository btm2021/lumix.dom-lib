// typo/s4c-raffia-tab-latch · Chữ nút raffia
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=4205;
let amplitude=4;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_raffia_tab_latch_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let e=(q+count*3-i*3)%120;
    let latch=e>=32&&e<=74?1:0;
    let d=i%3-1;
    glyph[i].x=bx[i]+d*latch*max(1,amplitude/3);
    glyph[i].y=by[i]+(latch>0?-amplitude/2:0);
    i++;
  }
}
export function s4c_raffia_tab_latch_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_raffia_tab_latch_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
