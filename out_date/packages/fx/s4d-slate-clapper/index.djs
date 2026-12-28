// fx/s4d-slate-clapper · Lumix gallery and cinema collection, edition D.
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
  clear(#0c1018);
  let x=W/4;let ww=W/2;
  let y=H/2;
  fill(x,y,ww,H/4,#263849);
  fill(x+5,y+5,ww-10,3,#467387);
  fill(x+8,y+H/6,ww/2,2,#83aeb4);
  let arm=min(ph,255-ph)*H/500;
  let i=0;while(i<10){
   let xx=x+i*ww/10;
   fill(xx,y-4-arm*i/9,max(2,ww/10),3,i%2==0 ? #83aeb4 : #ecbd82);
   i++;
  }
  fill(x-2,y-5,4,5,#ecbd82);
}
