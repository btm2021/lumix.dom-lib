// border/s4d-velour-cordon · Lumix gallery and cinema collection, edition D.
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
  clear(#140e13);
  let i=0;while(i<9){
   let a=(ph*360/256+29*i)%360;
   let yy=5+i*(H-10)/9;
   let bend=int(sin(fix(a))*3);
   let x=6+bend;
   fill(x,yy,5,2,i%3==0?#9f7582:#6f485a);fill(x-1,yy+2,2,2,#3e2534);
   fill(W-x-5,yy,5,2,i%3==0?#e4ba95:#6f485a);
   i++;
  }
  fill(W/8,3,W*3/4,2,#3e2534);fill(W/8,H-5,W*3/4,2,#3e2534);
}
