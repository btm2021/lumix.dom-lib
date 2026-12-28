// border/s4d-label-brackets · Lumix gallery and cinema collection, edition D.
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
  clear(#0d1816);
  let q=min(ph,255-ph);
  let a=12+q*W/900;
  let b=10+(127-q)*W/980;
  fill(3,6,2,H/3,#41605a);fill(3,6,a,2,#769187);fill(3+a,4,5,5,#ddcfa9);
  fill(W-5,H-8-H/3,2,H/3,#41605a);fill(W-3-b,H-8,b,2,#769187);fill(W-8-b,H-10,5,5,#ddcfa9);
  fill(3,H-7,W/5,1,#273c3b);fill(W-W/5,6,W/5-3,1,#273c3b);
}
