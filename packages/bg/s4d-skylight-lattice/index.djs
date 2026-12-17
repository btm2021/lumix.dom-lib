// bg/s4d-skylight-lattice · Lumix gallery and cinema collection, edition D.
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
  clear(#09131a);
  let i=0;
  while(i<9){
   let base=i*W/9;
   let shift=((ph+i*29)%256)*W/1200;
   let span=max(2,W/12);
   fill(base+shift,0,2,H,#233b4b);
   fill(base+shift+2,H/5,span,H*3/5,i%2==0 ? #162731 : #2e4f5c);
   fill(base+shift+span,H/5,2,H*3/5,#486879);
   i++;
  }
}
