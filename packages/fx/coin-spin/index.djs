// fx/coin-spin 0.1.0: Oblique spinning coin with a milled rim, diamond mint mark and a floor reflection (opaque canvas, card VM).
// Đồng xu xoay. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 1;
let cycle = 5300;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift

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

  let r = max(3,R*4/5);
  let rx = max(1,abs(sn(A+90,r)));
  let half = r;
  let j = 0;
  while (j <= r) {
    while (half*half+j*j>r*r+r/2) { half--; }
    let a = rx*half/r;
    for (s in 0..2) {
      let y = Y-2+(s==0 ? j : 0-j);
      fill(X-a-2,y,a*2+5,1,j%4<2 ? low : ink);
      fill(X-a,y,a*2+1,1,j > r-2 ? hot : ink);
      if (a>2 && j<r-3) { fill(X-a+2,y,a*2-3,1,low); }
      if (j<r/2) {
        let q = (r/2-j)*rx/r;
        fill(X-q,y,2*q+1,1,hot);
      }
    }
    j++;
  }
  fill(X-rx,Y+r+2,rx*2+1,2,shade);
}
