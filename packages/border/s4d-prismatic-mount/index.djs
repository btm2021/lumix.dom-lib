// border/s4d-prismatic-mount · Lumix gallery and cinema collection, edition D.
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
  clear(#100f20);
  let i=0;while(i<9){
   let x=2+i*2;let z=(ph/12+i)%12;
   let c=z<3?#d9b2b6:(z<7?#8b6892:#58476b);
   fill(x,2+i/3,4,2,c);fill(W-x-4,2+i/3,4,2,#58476b);
   fill(x,H-4-i/3,4,2,#58476b);fill(W-x-4,H-4-i/3,4,2,c);
   i++;
  }
  fill(3,11,2,H-22,#2e2845);fill(W-5,11,2,H-22,#2e2845);
}
