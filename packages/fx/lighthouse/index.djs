// fx/lighthouse 0.1.0: A striped lighthouse throwing a moving fan of light over rolling wavelets (opaque canvas, card VM).
// Hải đăng. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 0;
let cycle = 8200;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift

// Dominant-axis interpolation, including single-point segments.
function line(x0: int, y0: int, x1: int, y1: int, c: color) {
  let dx = x1 - x0;
  let dy = y1 - y0;
  let n = max(1, max(abs(dx), abs(dy)));
  let k = 0;
  while (k <= n) {
    pixel(x0 + dx * k / n, y0 + dy * k / n, c);
    k++;
  }
}

// Fixed-point sine, angle in degrees.
function sn(a: int, r: int): int {
  return int(sin(fix((a + 7200) % 360)) * r);
}

/** Size in pixels, period in milliseconds, tintv selects Tint. */
export function setup(w: int, h: int, period: int, tintv: int) {
  W = max(1, w);
  H = max(1, h);
  T = clamp(tintv, 0, 3);
  cycle = clamp(period, 2200, 14000);
  elapsed = 0;
  phase = 0;
}

/** Advance on the app clock, ignoring stalls beyond 100 ms. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  elapsed = (elapsed + d) % cycle;
  phase = elapsed * 4096 / cycle;
}

/** Draw from current state, without clearing unrelated pixels explicitly. */
export function paint() {
  let X = W / 2;
  let Y = H / 2;
  let R = max(2, min(30, min(W, H) / 2 - 2));
  let A = phase * 360 / 4096;
  let shade = T == 0 ? #0b2745 : (T == 1 ? #401706 : (T == 2 ? #321550 : #0c312f));
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let top = Y-R/2;
  let beam = sn(A,W*2/5);
  let end = Y-R/3+sn(2*A,R/4);
  let n = min(64,abs(beam));
  let k = 0;
  while (k<n) {
    let x = X+beam*k/n;
    let y = top+(end-top)*k/n;
    let half = 1+k*R/4/n;
    fill(x,y-half,abs(beam)/n+1,2*half+1,k<10 ? ink : (k<33 ? low : shade));
    k++;
  }
  let j = 0;
  while (j<R) {
    let width = 3+j/7;
    fill(X-width,top+3+j,2*width+1,1,j*4/R%2==0 ? pop : hot);
    j++;
  }
  fill(X-6,top+2,13,2,ink);
  fill(X-4,top-3,9,5,hot);
  line(X-6,top-4,X,top-9,pop);
  line(X+6,top-4,X,top-9,pop);
  for (i in 0..24) {
    let x = i*W/24;
    fill(x,Y+R*2/3+sn(A+i*50,3),max(2,W/24-1),2,i%3==0 ? ink : low);
  }
}
