// bg/s4d-duotone-matting · Lumix gallery and cinema collection, edition D.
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
  clear(#0e0f1c);
  let slip=int(sin(fix(ph*360/256))*(W/11));
  let j=0;
  while(j<8){
   let edge=W/2+j*W/24+slip;
   let y=j*H/8;
   fill(edge,y,W-edge,H/8+1,j%2==0 ? #1f223c : #2f3550);
   fill(edge+W/9,y,max(1,W/13),H/8+1,#433e58);
   if(j%3==0){fill(edge-2,y,2,H/8+1,#5b5065);}
   j++;
  }
}
