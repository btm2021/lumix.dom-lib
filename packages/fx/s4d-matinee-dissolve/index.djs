// fx/s4d-matinee-dissolve · Lumix gallery and cinema collection, edition D.
let W = 192;
    let H = 64;
    let cycle = 5600;
    let clockMs = 0;
    let ph = 0;

    export function setup(w: int, h: int, periodIn: time) {
      W = max(16, w);
      H = max(12, h);
      cycle = clamp(int(periodIn), 2400, 12000);
      clockMs = 0;
      ph = 0;
    }

    export function step(dt: time) {
      clockMs = (clockMs + clamp(int(dt), 0, 100)) % cycle;
      ph = clockMs * 256 / cycle;
    }

export function paint() {
  clear(#15101b);
  let t=min(ph,255-ph);
  let i=0;
  while(i<6){
   let yy=H/3+i*H/18;
   let a=(t+i*11)%128;
   let col=a<32 ? #392c46 : (a<65 ? #54465a : (a<100 ? #837186 : #bd9f92));
   let rev=a<32 ? #bd9f92 : (a<65 ? #837186 : (a<100 ? #54465a : #392c46));
   fill(W/7+i*2,yy,W/3-i*2,H/18+1,col);
   fill(W*4/7+i*2,yy,W/3-i*2,H/18+1,rev);
   i++;
  }
}
