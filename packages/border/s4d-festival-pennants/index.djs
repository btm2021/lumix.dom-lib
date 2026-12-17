// border/s4d-festival-pennants · Lumix gallery and cinema collection, edition D.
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
  clear(#12121e);
  fill(4,3,W-8,2,#30304a);fill(4,H-5,W-8,2,#30304a);
  let i=0;while(i<12){
   let x=7+i*(W-14)/12;
   let q=(ph+i*19)%256;
   let y=4+min(q,255-q)/44;
   let c=i%3==0?#987482:#625374;
   fill(x,y,7,3,c);fill(x+1,y+3,5,2,c);fill(x+2,y+5,3,1,#e8c17f);
   if(i%3==0){fill(x,H-8,6,2,#625374);}
   i++;
  }
}
