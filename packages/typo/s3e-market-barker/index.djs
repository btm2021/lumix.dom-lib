// typo/s3e-market-barker 0.1.0 - A stepped call-and-response moves alternate glyph banks through offset positions.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3290;
let base: color=#9ed0c8;
let lit: color=#f9bd72;
export function s3e_market_barker_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_market_barker_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_market_barker_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=(p+17*(i%2)+5*i)%128; let bump=q<32 ? (q/8)*2 : q<72 ? 8 : max(0,8-(q-72)/5);
  letters[i].y=yy[i]-(i%2==0 ? bump : bump/2);
  letters[i].x=xx[i]+(q>=33 && q<67 ? 2 : 0);
  letters[i].alpha=214+(q/12)*3; letters[i].color=q<32 ? lit : base;
 
  i++;
 }
}
