// border/s4d-guide-plan-frame · Lumix gallery and cinema collection, edition D.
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
  clear(#0d151e);
  let i=0;while(i<4){
   let x=i%2==0?4:W-20;
   let y=i<2?4:H-11;
   fill(x,y,16,2,#4b647c);fill(x+4,y+2,2,5,#8ba1b1);
   fill(x+(ph/32+i)%9,y,3,2,#e3c28a);
   i++;
  }
  let u=ph*W/256;
  fill(u,2,8,2,#8ba1b1);fill(W-u-8,H-4,8,2,#8ba1b1);
  fill(2,H/4,2,H/2,#2a3a4d);fill(W-4,H/4,2,H/2,#2a3a4d);
}
