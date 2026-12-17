// border/s4d-crosshatched-mat · Lumix gallery and cinema collection, edition D.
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
  clear(#0b1420);
  let i=0;while(i<12){
   let x=6+i*(W-12)/12;
   let t=(ph/22+i)%12;
   let c=t<3?#8395ab:#536d84;
   fill(x,3,3,5,c);fill(x+2,5,3,2,t<2?#dbcb99:#25384b);
   fill(W-x-3,H-8,3,5,c);fill(W-x-5,H-7,3,2,t<2?#dbcb99:#25384b);
   i++;
  }
  fill(3,11,2,H-22,#25384b);fill(W-5,11,2,H-22,#25384b);
}
