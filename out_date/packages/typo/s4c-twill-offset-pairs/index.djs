// typo/s4c-twill-offset-pairs · Chữ chéo đôi twill
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=6784;
let amplitude=4;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_twill_offset_pairs_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let p=tri((q+(i/2)*10)%120);
    let local=p>42?2:p>23?1:0;
    let dir=i%2==0?-1:1;
    glyph[i].x=bx[i]+dir*local*max(1,amplitude/4);
    glyph[i].alpha=255-15*local;
    i++;
  }
}
export function s4c_twill_offset_pairs_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_twill_offset_pairs_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
