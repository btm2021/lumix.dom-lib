// border/s4d-woodcut-tessera · Lumix gallery and cinema collection, edition D.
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
  clear(#101313);
  fill(15,3,W-30,2,#293b3c);fill(15,H-5,W-30,2,#293b3c);
  let i=0;while(i<7){
   let x=2+i*3;
   let y=3+i/2;
   let c=(i+ph/32)%5<2 ? #e7d4a5 : #55706a;
   fill(x,y,3,2,c);fill(W-x-3,H-y-2,3,2,c);
   fill(x,H-y-2,2,2,#9bb4a0);fill(W-x-2,y,2,2,#9bb4a0);
   i++;
  }
}
