// fx/hourglass 0.1.0: Sand timer alternating gravity with a narrowed stream and accumulating pile (opaque canvas, card VM).
// Đồng hồ cát. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 1;
let cycle = 10600;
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
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let r = max(4,R*4/5);
  let u = phase % 2048;
  let sign = phase<2048 ? 1 : 0-1;
  let h = (2048-u)*r/2048;
  for (i in 0..2) {
    let s = 2*i-1;
    fill(X-r*3/4-2,Y+s*r-1,3*r/2+5,3,ink);
    line(X-r*3/4,Y+s*r,X-1,Y,low);
    line(X+r*3/4,Y+s*r,X+1,Y,low);
  }
  let k = 2;
  while (k<r-2) {
    let width = max(0,k*3/4-2);
    if (k<h) { fill(X-width,Y-sign*k,width*2+1,1,hot); }
    if (k>h) { fill(X-width,Y+sign*k,width*2+1,1,ink); }
    if (k<=h && (k+4-u*60/2048%4)%4<2) { fill(X,Y+sign*k,2,1,pop); }
    k++;
  }
}
