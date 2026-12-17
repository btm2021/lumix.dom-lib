// fx/s4d-reel-tension · Lumix gallery and cinema collection, edition D.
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
  clear(#121218);
  let x0=W/6;
  let x1=W*5/6;
  let base=H/2;
  fill(x0-7,base-7,14,14,#696477);
  fill(x1-7,base-7,14,14,#696477);
  fill(x0-2,base-2,5,5,#121218);
  fill(x1-2,base-2,5,5,#121218);
  let bend=int(sin(fix(ph*360/256))*(H/5));
  let i=0;
  while(i<16){
   let dx=(x1-x0)*i/16;
   let by=base+bend*4*i*(16-i)/256;
   fill(x0+dx,by,max(2,(x1-x0)/16),2,i%4==0 ? #ded19e : #a58f99);
   i++;
  }
}
