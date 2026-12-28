// fx/paper-plane 0.1.0: Folded paper plane following a sine path with a broken vapor trail (opaque canvas, card VM).
// Máy bay giấy. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 0;
let cycle = 10200;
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
  let Y = H / 2;
  let R = max(2, min(30, min(W, H) / 2 - 2));
  let A = phase * 360 / 4096;
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let r = max(4,R*2/3);
  let span = W+3*r;
  let x = phase*span/4096-r;
  let y = Y+sn(A,R/2);
  for (i in 0..11) {
    let u = (phase+4096-(i+1)*148)%4096;
    let px = u*span/4096-r;
    let py = Y+sn(u*360/4096,R/2);
    fill(px-1,py-1,4,2,i<4 ? ink : low);
  }
  let k = 0;
  while (k<r*2) {
    let a = (2*r-k);
    let mid = y+r/4-k/3;
    fill(x-r+k,mid-a/2,1,a/2+1,hot);
    if (k>r/2) { fill(x-r+k,mid+1,1,a/3+1,ink); }
    k++;
  }
  line(x-r/2,y+r/3,x+r,y-2*r/5,low);
  line(x-r/2,y+r/3,x-r/2,y+r*2/3,pop);
}
