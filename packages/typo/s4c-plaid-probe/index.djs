// typo/s4c-plaid-probe · Chữ dò kẻ caro
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=4963;
let amplitude=4;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_plaid_probe_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let line=(i/2+q/30)%4;
    let mark=q/15%max(1,count);
    glyph[i].color=line==0?#e3b282:line==1?#85b4a1:line==2?#a8a9d7:#efe6d5;
    glyph[i].x=bx[i]+(mark==i?amplitude/4:0);
    i++;
  }
}
export function s4c_plaid_probe_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_plaid_probe_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
