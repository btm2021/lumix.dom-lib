// bg/s4d-ticket-pulp · Lumix gallery and cinema collection, edition D.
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
  clear(#120e12);
  let i=0;
  while(i<4){
   let y=i*H/4;
   let x=W/3+((ph+i*64)%256)*W/700;
   let span=W/2;
   fill(x,y+2,span,max(3,H/4-4),i%2==0 ? #352429 : #4a353a);
   fill(x+span/6,y+2,6,3,#120e12);
   fill(x+span/2,y+H/4-5,6,3,#120e12);
   fill(x+3,y+H/8,span-6,1,#74524b);
   i++;
  }
}
