// bg/s4d-stone-foil · Lumix gallery and cinema collection, edition D.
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
  clear(#0d1111);
  let j=0;
  while(j<5){
   let i=0;
   while(i<9){
     let x=i*W/9+(j%2)*W/18;
     let y=j*H/5;
     let t=(i*23+j*31+ph)%256;
     fill(x,y,max(3,W/9-2),max(3,H/5-3),i%3==0 ? #35372e : #222725);
     if(t<70) {fill(x+1,y+1,max(2,W/18),3,t<25 ? #675843 : #494839);}
     i++;
   }
   j++;
  }
}
