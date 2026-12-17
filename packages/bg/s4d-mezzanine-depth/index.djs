// bg/s4d-mezzanine-depth · Lumix gallery and cinema collection, edition D.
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
  clear(#0b1113);
  let z=0;
  while(z<3){
   let y=H/4+z*H/5;
   let edge=int(sin(fix((ph*360/256+80*z)%360))*(W/16));
   let x=W/4+z*W/10+edge;
   let c=z==0 ? #1a2a28 : (z==1 ? #273a34 : #335347);
   fill(x,y,W/2,max(4,H/8),c);
   fill(x-7,y-2,W/3,1,#517266);
   let j=0;
   while(j<6){fill(x+j*W/11,y+1,2,H/9,#1a2a28);j++;}
   z++;
  }
}
