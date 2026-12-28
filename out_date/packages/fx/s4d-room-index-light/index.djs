// fx/s4d-room-index-light · Lumix gallery and cinema collection, edition D.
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
  clear(#081723);
  let t=ph*7/256;
  let y=H/3;
  let i=0;
  while(i<7){
   let x=W/12+i*W/8;
   fill(x,y,W/11,H/4,i==t ? #88a9b5 : #2a4057);
   fill(x+2,y+2,W/15,H/16,#081723);
   fill(x+2,y+H/6,5,2,i==t ? #e6bc7f : #426782);
   i++;
  }
}
