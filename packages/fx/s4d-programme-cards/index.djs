// fx/s4d-programme-cards · Lumix gallery and cinema collection, edition D.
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
  clear(#0d1620);
  let i=0;
  while(i<3){
   let q=(ph+i*85)%256;
   let x=W/4+q*W/520;
   let y=H/3+i*H/12;
   let h=H/5;
   let c=q<90 ? #7d94a0 : (q<175 ? #405c75 : #293c55);
   fill(x,y,W/4,h,c);
   fill(x+4,y+3,W/6,2,#0d1620);
   fill(x+W/5,y+1,3,4,#e3c68a);
   i++;
  }
}
