// fx/s4d-reticle-parallax · Lumix gallery and cinema collection, edition D.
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
  clear(#0b1519);
  let m=int(sin(fix(ph*360/256))*(W/11));
  let i=0;
  while(i<2){
   let x=W/2+(i==0 ? m : -m);
   let y=H/2+(i==0 ? m/4 : -m/4);
   let w=W/6+i*5;let h=H/6+i*3;
   let c=i==0 ? #95b4a2 : #5d7b82;
   fill(x-w,y-h,w/2,2,c);fill(x+w-w/2,y-h,w/2,2,c);
   fill(x-w,y+h,w/2,2,c);fill(x+w-w/2,y+h,w/2,2,c);
   fill(x-w,y-h,2,h/2,c);fill(x+w,y-h,2,h/2,c);
   i++;
  }
  fill(W/2-3,H/2,7,2,#f2ce8b);
}
