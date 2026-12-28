// bg/s4d-metadata-bands · Lumix gallery and cinema collection, edition D.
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
  clear(#0b1119);
  let r=0;
  while(r<3){
   let y=(r+1)*H/4;
   let i=0;
   while(i<5){
     let p=r==1 ? 255-ph : ph;
     let x=((i*51+p+20*r)%256)*W/256;
     let wide=2+(i*11+r*7)%23;
     fill(x,y,wide,2,i%2==0 ? #2b3b51 : #1a2537);
     fill(x-3,y-1,2,4,#586c81);
     i++;
   }
   fill(W*2/3,y+4,W/4,1,#384f66);
   r++;
  }
}
