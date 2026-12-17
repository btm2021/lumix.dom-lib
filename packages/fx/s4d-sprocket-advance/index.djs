// fx/s4d-sprocket-advance · Lumix gallery and cinema collection, edition D.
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
  clear(#0d121b);
  let y=H/3;
  fill(0,y,W,H/3,#26394a);
  fill(W/3,y+5,W/3,max(3,H/3-10),#0d121b);
  let i=0;
  while(i<11){
   let x=((i*23+ph)%256)*W/256;
   fill(x,y+1,4,3,#dfc17c);
   fill(x,y+H/3-4,4,3,#819b9f);
   i++;
  }
  fill(W/3-3,y-3,2,H/3+6,#4c6979);
  fill(W*2/3,y-3,2,H/3+6,#4c6979);
}
