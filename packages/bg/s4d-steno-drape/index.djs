// bg/s4d-steno-drape · Lumix gallery and cinema collection, edition D.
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
  clear(#170c13);
  let i=0;
  let sway=min(ph,255-ph);
  while(i<7){
   let x=i*W/18+sway*(7-i)/70;
   let y=(i*H/25);
   let g=max(4,W/17);
   fill(x,0,g,H-y,i%2==0 ? #29111d : #411928);
   fill(W-x-g,y,g,H-y,i%2==0 ? #411928 : #29111d);
   fill(x+g/2,0,2,H-y,#562934);
   fill(W-x-g+g/2,y,2,H-y,#683943);
   i++;
  }
}
