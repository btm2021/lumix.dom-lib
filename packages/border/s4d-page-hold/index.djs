// border/s4d-page-hold · Lumix gallery and cinema collection, edition D.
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
  clear(#14121b);
  let t=min(ph,255-ph);
  let a=7+t*W/380;
  fill(a,2,11,5,#9185a0);fill(W-a-11,H-7,11,5,#9185a0);
  fill(a+2,4,5,2,#d6bb9c);fill(W-a-9,H-6,5,2,#d6bb9c);
  fill(3,6,2,H-12,#5f5572);fill(W-5,6,2,H-12,#5f5572);
  let i=0;while(i<6){fill(3,7+i*(H-14)/6,5,1,#39344f);fill(W-8,7+i*(H-14)/6,5,1,#39344f);i++;}
}
