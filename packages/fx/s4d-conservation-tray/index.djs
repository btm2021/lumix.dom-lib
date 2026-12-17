// fx/s4d-conservation-tray · Lumix gallery and cinema collection, edition D.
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
  clear(#111812);
  let y=H/3;
  let i=0;
  while(i<4){
   let p=(ph+64*i)%256;
   let x=p*W/256-W/16;
   let w=W/6;
   fill(x,y,w,H/3,#304333);
   fill(x+1,y+1,w-2,H/10,#58734d);
   fill(x+3,y+H/7,w/3,2,#8ca478);
   if(abs(x-W/2)<W/7){fill(x+w/2,y+H/5,6,3,#d8c58b);}
   i++;
  }
}
