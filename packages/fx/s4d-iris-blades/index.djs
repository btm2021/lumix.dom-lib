// fx/s4d-iris-blades · Lumix gallery and cinema collection, edition D.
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
  clear(#0c1519);
  let s=min(ph,255-ph);
  let x=W/2;
  let y=H/2;
  let i=0;
  while(i<7){
   let row=i-3;
   let outer=W/5-abs(row)*W/52;
   let opening=max(2,outer*s/150);
   let yy=y+row*H/17;
   fill(x-outer,yy,outer-opening,4,i%2==0 ? #41616c : #78a59f);
   fill(x+opening,yy,outer-opening,4,i%2==0 ? #78a59f : #41616c);
   fill(x-outer-2,yy,2,4,#e0ca83);
   fill(x+outer,yy,2,4,#213945);
   i++;
  }
}
