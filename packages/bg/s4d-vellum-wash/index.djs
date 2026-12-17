// bg/s4d-vellum-wash · Lumix gallery and cinema collection, edition D.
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
  clear(#110d11);
  let i=0;
  while(i<7){
   let y=i*H/7;
   let shift=int(sin(fix((ph*360/256+i*28)%360))*(W/10));
   let a=W*2/5+i*W/20+shift;
   let c=i%3==0 ? #1c151a : (i%3==1 ? #2a1d22 : #3a2a29);
   fill(a,y,max(2,W-a),max(1,H/7),c);
   fill(a+6,y+1,3,max(1,H/7-2),#573933);
   i++;
  }
}
