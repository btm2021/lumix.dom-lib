// typo/s4e-neon-lane-merge 0.1.0 - Letter groups alternate merges from diagonal guide lanes with a fixed resting baseline.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3770;
let base: color=#9daed2;
let lit: color=#f0c28e;
export function s4e_neon_lane_merge_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_neon_lane_merge_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_neon_lane_merge_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let packet=(p+30*(i%3))%128;
  let d=packet<44 ? 11-packet/4 : packet>97 ? (packet-97)/4 : 0;
  letters[i].x=xx[i]+(i%2==0 ? -d : d);
  letters[i].y=yy[i]+(i%2==0 ? -1 : 1)*d/2;
  letters[i].color=packet>43 && packet<67 ? lit : base;
 
  i++;
 }
}
