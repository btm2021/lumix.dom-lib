// border/s4c-tricot-chevron-grid · Viền móc đan tricot
let W=192;
let H=64;
let palette=3;
let run=8350;
let ticks=0;
let phase=0;
export function setup(w: int,h: int,p: int,period: int) {
  W=w; H=h; palette=clamp(p,0,4); run=clamp(period,4000,15000);
  ticks=0; phase=0;
}
export function step(dt: time) {
  ticks=(ticks+clamp(int(dt),0,100))%run;
  phase=muldiv(ticks,96,run);
}
function tri(x: int): int { return 48-abs((phase+x)%96-48); }
function A(): color {return palette==0?#100d12:palette==1?#130e0a:palette==2?#120e19:palette==3?#0c1712:#0c141e;}
function D(): color {return palette==0?#241b26:palette==1?#2d2119:palette==2?#271f35:palette==3?#162b23:#17293a;}
function E(): color {return palette==0?#423345:palette==1?#55402f:palette==2?#473953:palette==3?#2b4135:#344c60;}
function F(): color {return palette==0?#b47981:palette==1?#ca9b5d:palette==2?#a180c0:palette==3?#79a887:#76a8c8;}
function Hc(): color {return palette==0?#efb385:palette==1?#f6ce8f:palette==2?#dec2f3:palette==3?#c9e2af:#c2e0f3;}
function B(x: int,y: int,w: int,h: int,c: color) {
  let one=max(0,x); let two=max(0,y); let hi=min(W,x+w); let hj=min(H,y+h);
  if(hi>one && hj>two){fill(one,two,hi-one,hj-two,c);}
}
function P(x: int,y: int,w: int,h: int,c: color) {
  let a=max(0,y); let b=min(8,y+h);
  if(b>a){B(x,a,w,b-a,c); B(x,H-b,w,b-a,c);}
}
function Q(x: int,y: int,w: int,h: int,c: color) {
  let a=max(0,y); let b=min(8,y+h);
  if(b>a){B(x,a,w,b-a,c); B(W-x-w,H-b,w,b-a,c);}
}
function S(x: int,y: int,w: int,h: int,c: color) {
  let a=max(0,x); let b=min(8,x+w);
  if(b>a){B(a,y,b-a,h,c);B(W-b,y,b-a,h,c);}
}

export function paint() {
  if(W<64||H<32){return;}
  clear(#000000);
  let w=W/7;let r=phase/16;
  for(i in 0..7){
    let x=i*w+3;
    for(j in 0..3){
      let p=j*3;
      P(x+p,1+j*2,4,2,i==r?Hc():F());
      P(x+14-p,1+j*2,4,2,i==6-r?Hc():E());
    }
  }
}
