// border/s4d-mat-suspension · Lumix gallery and cinema collection, edition D.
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
  clear(#101420);
  let i=0;while(i<4){
   let p=(ph+64*i)%256;
   let m=min(p,255-p)/18;
   let x=i%2==0?3:W-25;
   let y=i<2?3:H-10;
   fill(x,y,20,2,#273247);fill(x+m,y+1,9,3,#7a93a1);
   fill(x+4,y,2,6,#4d5f76);fill(x+m+2,y+2,4,2,#e8ca9e);
   i++;
  }
  fill(3,H/4,2,H/2,#4d5f76);fill(W-5,H/4,2,H/2,#4d5f76);
}
