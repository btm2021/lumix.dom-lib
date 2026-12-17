// typo/s4c-bias-cut-lettering · Chữ xéo canh sợi
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=7542;
let amplitude=4;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_bias_cut_lettering_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let pos=i*2-count+1;
    let q0=tri(q)*2-60;
    glyph[i].y=by[i]+muldiv(pos*amplitude,q0,60*max(1,count));
    i++;
  }
}
export function s4c_bias_cut_lettering_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_bias_cut_lettering_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
