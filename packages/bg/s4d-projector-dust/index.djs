// bg/s4d-projector-dust · Lumix gallery and cinema collection, edition D.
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
  clear(#100f18);
  let i=0;
  let shift=int(sin(fix(ph*360/256))*(H/12));
  while(i<8){
   let x=W/2+i*W/17;
   let span=3+i*2;
   let y=H/2-span/2+shift;
   fill(x,y,W/17,span,i<3 ? #342642 : #241a30);
   fill(x,y+span-2,W/22,2,#50354e);
   i++;
  }
  i=0;
  while(i<12){
   let x=W/2+((19*i+ph/2)%128)*W/256;
   let y=(i*31+ph/7)%64*H/64;
   if((i*17+ph)%64<31){fill(x,y,2,2,#76536b);}
   i++;
  }
}
