// border/s4d-split-mat-corners · Lumix gallery and cinema collection, edition D.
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
  clear(#13151a);
  let i=0;while(i<4){
   let p=(ph+i*64)%256;
   let g=min(p,255-p)/14;
   let x=i%2==0?4-g/3:W-18+g/3;
   let y=i<2?3:H-9;
   fill(x,y,12,2,#516565);fill(x+g/2,y+2,8,3,#819081);fill(x+g/2,y+5,3,2,#d3bc86);
   i++;
  }
  fill(W/4,2,W/2,1,#303d43);fill(W/4,H-3,W/2,1,#303d43);
}
