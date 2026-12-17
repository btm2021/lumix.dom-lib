// typo/s4c-pile-rake · Chữ chải nhung
let glyph: el[24];
let bx: int[24];
let by: int[24];
let count=0;
let elapsed=0;
let phase=-1;
let period=6177;
let amplitude=6;
function tri(p: int): int { return 60-abs(p-60); }
export function s4c_pile_rake_add(e: el) {
  if (count>=24) { return; }
  glyph[count]=e; bx[count]=e.x; by[count]=e.y; count++;
}
function drawGlyphs(q: int) {
  if(count==0) { return; }
  let i=0;
  while (i<count) {
    let pos=muldiv(tri(q),max(1,count-1),60);
    let x=abs(i-pos);
    glyph[i].alpha=255-min(78,x*(amplitude+8));
    glyph[i].color=q<60?(x<=1?#f1be8e:#b68cb2):(x<=1?#c4e2df:#c7abc8);
    i++;
  }
}
export function s4c_pile_rake_setup(tempo: int, depth: int) {
  period=clamp(tempo,3200,14000); amplitude=clamp(depth,2,9);
  elapsed=0; phase=0; drawGlyphs(0);
}
export function s4c_pile_rake_step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%period;
  let ph=muldiv(elapsed,120,period);
  if(ph!=phase) { phase=ph; drawGlyphs(ph); }
}
