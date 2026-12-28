// fx/s4d-oval-spotlight · Lumix gallery and cinema collection, edition D.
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
  clear(#0b121e);
  let cx=W/2+int(sin(fix(ph*360/256))*(W/4));
  let i=0;
  while(i<9){
   let u=abs(4-i);
   let span=max(3,W/4-4*u);
   let y=H/3+i*H/30;
   fill(cx-span/2,y,span,H/20,u<2 ? #385266 : #20354a);
   if(u<3){fill(cx-span/4,y,span/2,H/20,u==0 ? #c1c8a5 : #618895);}
   i++;
  }
}
