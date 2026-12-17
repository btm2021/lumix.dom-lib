// fx/s4d-end-credit-strip · Lumix gallery and cinema collection, edition D.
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
  clear(#101016);
  let y=H/4;
  let i=0;
  while(i<8){
   let phase=(i*32+ph*3/4)%256;
   let h=phase*H/480;
   let w=(i%3+2)*W/13;
   let x=(W-w)/2;
   fill(x,y+h,w,2,i%3==0 ? #869895 : #4d5d6d);
   if(i%3==2){fill(x-5,y+h,3,2,#dfbb7f);}
   i++;
  }
  fill(W/8,H*3/4,W*3/4,1,#2c3442);
}
