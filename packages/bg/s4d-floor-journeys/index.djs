// bg/s4d-floor-journeys · Lumix gallery and cinema collection, edition D.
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
  clear(#111511);
  let y=H*4/5;
  let i=0;
  while(i<3){
   let x=(i+1)*W/5;
   let top=H/5+i*H/7;
   fill(x,top,2,y-top,#354337);
   fill(x,top,W/4,2,#242d24);
   fill(x,y,W/5,2,#51634a);
   let q=(ph+i*58)%256;
   let xx=x+q*W/1280;
   fill(xx,y-1,5,4,#687f55);
   fill(x-3,top-2,7,6,#51634a);
   i++;
  }
}
