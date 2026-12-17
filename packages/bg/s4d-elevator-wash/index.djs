// bg/s4d-elevator-wash · Lumix gallery and cinema collection, edition D.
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
  clear(#0a131a);
  let k=0;
  while(k<4){
   let x=W*(4+k)/12;
   let t=(ph+k*63)%256;
   let y=H/6+min(t,255-t)*H/286;
   fill(x,y,W/5,3,#2b5260);
   fill(x+3,y+3,W/7,H/11,#203b46);
   fill(x,y-4,1,H/6+6,#162734);
   fill(x+W/10,y-2,6,2,#4a6976);
   k++;
  }
}
