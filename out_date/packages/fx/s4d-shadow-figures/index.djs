// fx/s4d-shadow-figures · Lumix gallery and cinema collection, edition D.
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
  clear(#110e17);
  let ground=H*3/4;
  fill(W/7,ground,W*5/7,1,#3d2d48);
  let a=min(ph,255-ph)*W/620;
  let i=0;
  while(i<2){
   let x=i==0 ? W/4+a : W*3/4-a;
   let h=H/3+(i*H/16);
   fill(x-6,ground-h,12,h,#64475f);
   fill(x-9,ground-h/2,18,h/2,#3d2d48);
   fill(x-4,ground-h-4,8,4,#9a697d);
   fill(x+5,ground-h/2-2,9,2,#c8a18f);
   i++;
  }
}
