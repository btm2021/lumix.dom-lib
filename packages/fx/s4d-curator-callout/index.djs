// fx/s4d-curator-callout · Lumix gallery and cinema collection, edition D.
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
  clear(#0f1418);
  let i=0;
  while(i<3){
   let x=(i+1)*W/4;
   let y=H/3+i*H/10;
   let q=(ph+68*i)%256;
   let d=min(q,255-q)*W/960;
   fill(x-2,y-2,5,5,#ead9ab);
   fill(x+2,y,d+5,1,#4e6a65);
   fill(x+d+5,y-2,9,5,i%2==0 ? #8ba18a : #2c4145);
   fill(x+d+5,y+4,7,1,#4e6a65);
   i++;
  }
}
