// bg/s4d-curatorial-overprint · Lumix gallery and cinema collection, edition D.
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
  clear(#120e1e);
  let i=0;
  while(i<5){
   let d=int(sin(fix((ph*360/256+i*42)%360))*(W/15));
   let x=W/2+i*W/13+d;
   let y=3+i*H/10;
   fill(x,y,W/6,H/4,i%2==0 ? #201a2d : #32243c);
   fill(x,y+H/4-2,W/7,2,#48334d);
   fill(x+W/10,y+2,2,H/4-3,#685063);
   i++;
  }
}
