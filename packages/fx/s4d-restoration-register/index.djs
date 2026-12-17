// fx/s4d-restoration-register · Lumix gallery and cinema collection, edition D.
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
  clear(#0b1219);
  let t=min(ph,255-ph);
  let a=W/8-t*W/1400;
  let b=H/5-t*H/1000;
  let cx=W/2;let cy=H/2;
  let i=0;
  while(i<4){
   let dx=i%2==0 ? a : -a;
   let dy=i<2 ? b : -b;
   let x=cx+dx;let y=cy+dy;
   fill(x-4,y-2,8,4,#547179);
   fill(x-1,y-4,2,8,#80a09c);
   fill(x-1,y-1,2,2,#e3c283);
   i++;
  }
  fill(cx-4,cy,9,1,#263b4e);
  fill(cx,cy-4,1,9,#263b4e);
}
