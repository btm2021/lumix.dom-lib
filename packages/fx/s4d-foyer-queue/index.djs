// fx/s4d-foyer-queue · Lumix gallery and cinema collection, edition D.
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
  clear(#111119);
  let y=H/3;
  fill(0,y,W,1,#292943);
  fill(0,y+H/3,W,1,#292943);
  let i=0;
  while(i<11){
   let p=(ph+i*23)%256;
   let x=p*W/256;
   let bend=p/64;
   let r=bend==1 || bend==2 ? y+(p%128)*H/384 : (bend==0 ? y : y+H/3);
   fill(x,r,7,3,i%4==0 ? #d5bd92 : (i%2==0 ? #50607a : #8794a4));
   i++;
  }
}
