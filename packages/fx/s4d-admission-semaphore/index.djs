// fx/s4d-admission-semaphore · Lumix gallery and cinema collection, edition D.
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
  clear(#0a1420);
  let n=ph/52;
  let i=0;
  while(i<5){
   let x=(i+1)*W/6;
   let y=H/3;
   let rr=n==i ? 3 : 1;
   fill(x-7,y,14,H/3,#243952);
   fill(x-5,y+3,10,4,i==n ? #f1bb76 : #4b6172);
   fill(x-3,y+H/7,6,rr,i==n ? #8fae99 : #4b6172);
   i++;
  }
}
