// bg/s4d-catalogue-drawers · Lumix gallery and cinema collection, edition D.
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
  clear(#0b1313);
  let r=0;
  while(r<4){
   let i=0;
   while(i<7){
     let id=r*7+i;
     let d=(ph+id*21)%256;
     let lift=d<72 ? d/18 : (d<144 ? (144-d)/18 : 0);
     let x=i*W/7+1;
     let y=r*H/4+3+lift;
     fill(x,y,max(3,W/7-3),max(3,H/4-6),id%3==0 ? #20332e : #172625);
     fill(x+3,y+2,min(8,W/10),2,lift>=3 ? #486758 : #2f4a3c);
     i++;
   }
   r++;
  }
}
