// border/s4d-stub-perforation · Lumix gallery and cinema collection, edition D.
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
  clear(#141014);
  fill(4,3,W-8,2,#3a2936);fill(4,H-5,W-8,2,#3a2936);
  let i=0;while(i<10){
   let y=5+i*(H-10)/10;
   let c=(1+i)==ph/23 ? #e4b17f : #674e60;
   fill(4,y,5,3,c);fill(W-9,y,5,3,c);
   i++;
  }
  let x=8+min(ph,255-ph)*(W-20)/128;
  fill(x,2,5,4,#966f78);fill(W-x-5,H-6,5,4,#966f78);
}
