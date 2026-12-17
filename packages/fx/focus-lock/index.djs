// fx/focus-lock 0.1.0: A moving subject tracked by four focusing brackets that gradually lock (opaque canvas, card VM).
// Lấy nét tự động. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 3;
let cycle = 7300;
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

  let x = X+sn(A,min(W/4,R));
  let y = Y+sn(2*A,R/6);
  let s = R/2+sn(A+90,R/4);
  let edge = max(3,s/2);
  for (k in 0..4) {
    let bx = x+(k%2==0 ? 0-s : s);
    let by = y+(k<2 ? 0-s : s);
    let c = s <= R/3 ? hot : ink;
    fill(bx-(k%2==0 ? 0 : edge-2),by,edge,2,c);
    fill(bx,by-(k<2 ? 0 : edge-2),2,edge,c);
  }
  for (i in 0..4) {
    let a = 90*i;
    line(x+sn(a,R/5),y+sn(a+90,R/5),x+sn(a+90,R/5),y+sn(a+180,R/5),pop);
  }
  fill(x-1,y-1,3,3,hot);
  fill(X-W/4,Y+R-1,W/2,1,shade);
  fill(x-2,Y+R-2,4,3,low);
}
