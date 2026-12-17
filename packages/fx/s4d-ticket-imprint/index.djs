// fx/s4d-ticket-imprint · Lumix gallery and cinema collection, edition D.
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
  clear(#120d17);
  let y=H*5/8;
  fill(W/7,y,W*5/7,3,#674c61);
  let i=0;
  while(i<4){
   let p=(ph+i*64)%256;
   let stroke=min(p,255-p)*H/640;
   let x=(i+1)*W/5;
   fill(x-6,y-H/5+stroke,12,5,i%2==0 ? #986c77 : #342432);
   fill(x-1,y-H/4+stroke,3,5,#674c61);
   if(stroke>H/8){fill(x-4,y+5,8,4,#edb68d);}
   i++;
  }
}
