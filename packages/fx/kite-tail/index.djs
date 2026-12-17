// fx/kite-tail 0.1.0: Diamond kite with split panels and a sinuous tail tied with tiny bows (opaque canvas, card VM).
// Diều giấy. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 1;
let cycle = 9400;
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
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let x = X+sn(A,R)+R/2;
  let y = Y-R/5+sn(A*2,R/7);
  let r = max(3,R*2/3);
  let prevX = x;
  let prevY = y+r;
  for (k in 1..26) {
    let px = x-k*min(W/3,2*R)/25;
    let py = y+r+sn(k*20-2*A,k*R/130);
    line(prevX,prevY,px,py,low);
    if (k%6==1) {
      fill(px-2,py-2,2,5,ink);
      fill(px+1,py-1,2,3,pop);
    }
    prevX = px; prevY = py;
  }
  let j = 0-r;
  while (j<=r) {
    let w = max(1,(r-abs(j))*3/4);
    fill(x-w,y+j,w,1,j<0 ? ink : pop);
    fill(x,y+j,w,1,j<0 ? pop : ink);
    j++;
  }
  fill(x,y-r,1,2*r+1,hot);
  fill(x-r*3/4,y,3*r/2+1,1,hot);
}
