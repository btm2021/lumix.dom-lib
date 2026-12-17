// border/s4d-tessera-side · Lumix gallery and cinema collection, edition D.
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
  clear(#0e1819);
  let i=0;while(i<9){
   let y=4+i*(H-8)/9;
   let s=(ph/25+i)%12;
   let x=3+i%3;
   let c=s<3?#e6cf9b:(s<6?#7f9b93:#4f6768);
   fill(x,y,4,3,c);fill(W-x-4,H-y-3,4,3,c);
   i++;
  }
  fill(10,3,W-20,1,#283e41);fill(10,H-4,W-20,1,#283e41);
}
