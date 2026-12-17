// typo/s4c-poplin-wavefront · Chữ vải poplin có xung
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=7998;
let amplitude=6;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_poplin_wavefront_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let p=(q+120-i*12%120)%120;
    let gate=max(0,16-abs(p-45));
    glyph[i].y=by[i]-muldiv(amplitude,gate,16);
    glyph[i].color=p>45&&p<70?#f1c49e:#dad7e7;
    i++;
  }
}
export function s4c_poplin_wavefront_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_poplin_wavefront_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
