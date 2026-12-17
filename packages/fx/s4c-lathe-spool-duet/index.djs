// fx/s4c-lathe-spool-duet · Cặp guồng quay sợi
let W=192;
let H=64;
let palette=3;
let run=9300;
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

export function paint() {
  if(W<64||H<32){return;}
  clear(A());
  let mid=H/2;
  for(i in 0..2) {
    let cx=W/4+i*W/2;
    B(cx-11,mid-9,22,18,E()); B(cx-8,mid-13,16,26,F());
    B(cx-7,mid-7,14,14,A()); B(cx-2,mid-2,4,4,F());
    let t=(phase+i*36)%96/12;
    let dx=t<2?5:t<4?0:t<6?-5:0;
    let dy=t<2?0:t<4?(i==0?5:-5):t<6?0:(i==0?-5:5);
    B(cx+dx-1,mid+dy-1,3,3,Hc());
  }
}
