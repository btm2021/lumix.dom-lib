// bg/s4d-clerestory-light · Lumix gallery and cinema collection, edition D.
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
  clear(#09101b);
  let bay=0;
  let shift=min(ph,255-ph)*W/640;
  while(bay<5){
   let x=W/7+bay*W/6;
   fill(x,2,W/13,5,#1f3448);
   let i=0;
   while(i<5){
    fill(x+shift*i/5+i*2,8+i*H/11,max(3,W/13-i),H/11+1,i<2 ? #2b495c : #122436);
    i++;
   }
   fill(x-2,2,2,5,#3d5e70);
   bay++;
  }
}
