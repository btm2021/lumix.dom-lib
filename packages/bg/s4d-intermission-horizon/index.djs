// bg/s4d-intermission-horizon · Lumix gallery and cinema collection, edition D.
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
  clear(#080a16);
  let bend=H*3/5+int(sin(fix(ph*360/256))*(H/13));
  let i=0;
  while(i<5){
   let y=bend+i-2;
   fill(0,y,W,2,i<2 ? #171d34 : (i<4 ? #252846 : #333956));
   i++;
  }
  fill(0,H/9,W,2,#171d34);
  fill(0,H-H/9,W,2,#171d34);
  let x=ph*W/256;
  fill(x,bend-1,max(4,W/7),2,#50536b);
}
