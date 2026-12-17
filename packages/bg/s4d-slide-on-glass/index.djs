// bg/s4d-slide-on-glass · Lumix gallery and cinema collection, edition D.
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
  clear(#0a151d);
  let i=0;
  while(i<5){
   let t=(ph+i*51)%256;
   let x=W/3+t*W/520;
   let y=6+i*H/11;
   let w=W/4-i*W/30;
   fill(x,y,w,max(3,H/7),i%2==0 ? #214858 : #162d39);
   fill(x,y,2,max(3,H/7),#348070);
   fill(x+w-2,y+1,2,max(2,H/7-2),#57827c);
   i++;
  }
}
