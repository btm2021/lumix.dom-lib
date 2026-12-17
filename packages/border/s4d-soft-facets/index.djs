// border/s4d-soft-facets · Lumix gallery and cinema collection, edition D.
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
  clear(#100f1d);
  let t=min(ph,255-ph);
  let i=0;while(i<5){
   let x=4+i*W/20+t*W/700;
   let y=i%2;
   let c=i<2?#5d4b64:(i<4?#352f47:#211d33);
   fill(x,y,W/4,3,c);
   fill(W-x-W/4,H-3-y,W/4,3,c);
   i++;
  }
  let d=8+t*W/456;
  fill(d,2,5,3,#aa8a87);fill(W-d-5,H-5,5,3,#aa8a87);
}
