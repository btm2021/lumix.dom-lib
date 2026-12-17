// typo/s4e-market-exit-chain 0.1.0 - An offset chain of letters emphasizes the two near-edge glyphs before catching the opposite end.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4000;
let base: color=#ababc6;
let lit: color=#e8cd9a;
export function s4e_market_exit_chain_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_market_exit_chain_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_market_exit_chain_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let right=(p/16)%2==0; let rank=right ? i : n-i-1;
  let distance=abs(rank-p/17%(n+1));
  letters[i].x=xx[i]+(right ? 1 : -1)*(distance==0 ? 4 : 0);
  letters[i].y=yy[i]+(distance<2 ? 3-distance*3 : 0);
  letters[i].color=distance<2 ? lit : base;
 
  i++;
 }
}
