// border/s4d-room-code-rails · Lumix gallery and cinema collection, edition D.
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
  clear(#0a1521);
  let i=0;while(i<9){
   let y=6+i*(H-12)/9;let a=(i+ph/25)%10;
   let c=a==0?#e5c492:(a<3?#7595ab:#466682);
   fill(3,y,2+(i%3)*3,2,c);fill(W-6-(i%3)*3,y,2+(i%3)*3,2,c);
   i++;
  }
  fill(15,2,W-30,1,#243c55);fill(15,H-3,W-30,1,#243c55);
}
