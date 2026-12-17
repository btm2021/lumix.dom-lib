// border/s4d-stele-outline · Lumix gallery and cinema collection, edition D.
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
  clear(#101810);
  fill(9,3,W-18,2,#2d3d2e);fill(5,H-6,W-10,2,#2d3d2e);
  fill(5,8,2,H-19,#495f43);fill(W-7,8,2,H-19,#495f43);
  let i=0;while(i<5){
   let x=3+i*2;
   fill(x,H-3-i,W-x*2,1,i%2==0 ? #7f9a68 : #495f43);
   i++;
  }
  let y=7+min(ph,255-ph)*(H-24)/128;
  fill(W-8,y,6,4,#d7d08a);fill(W-9,y+5,8,2,#7f9a68);
}
