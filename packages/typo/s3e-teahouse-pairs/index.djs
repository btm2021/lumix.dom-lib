// typo/s3e-teahouse-pairs 0.1.0 - Left and right word pairs trade emphasis in a soft repeating balance.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=5080;
let base: color=#b2a6cf;
let lit: color=#f4cfa0;
export function s3e_teahouse_pairs_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_teahouse_pairs_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_teahouse_pairs_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let lv=wave(p+(i<n/2 ? 0 : 64),64,24);
  letters[i].x=xx[i]+(i<n/2 ? -1 : 1)*lv/5;
  letters[i].y=yy[i]+(i%2==0 ? lv/8 : -lv/8);
  letters[i].alpha=150+lv*4;
  letters[i].color=mix(base,lit,fix(lv)/24);
 
  i++;
 }
}
