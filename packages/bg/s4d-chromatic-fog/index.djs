// bg/s4d-chromatic-fog · Lumix gallery and cinema collection, edition D.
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
  clear(#110d19);
  let a=W*4/5+int(sin(fix(ph*360/256))*(W/12));
  let b=W/2+int(cos(fix(ph*360/256))*(W/11));
  let i=0;
  while(i<6){
   let y=i*H/6;
   let width=max(3,W/5-i*2);
   fill(a-i*W/23,y,width,H/6+1,i<3 ? #211b2e : #382e4a);
   fill(b+i*W/22,y+1,width/2,H/6,i<3 ? #302539 : #544366);
   i++;
  }
}
