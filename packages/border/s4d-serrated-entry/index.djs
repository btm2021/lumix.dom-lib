// border/s4d-serrated-entry · Lumix gallery and cinema collection, edition D.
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
  clear(#15121a);
  let i=0;while(i<15){
   let x=3+i*(W-6)/15;let b=2+(i%4)*1;
   let c=(i+ph/35)%8<2?#ebca97:#6f5570;
   fill(x,2,4,b,c);fill(x,H-b-2,4,b,i%2==0?#a8818b:c);
   i++;
  }
  fill(2,12,2,H-24,#3a3049);fill(W-4,12,2,H-24,#3a3049);
}
