// fx/loading-dots 0.1.0: Three bouncing dots with staggered landings and compressing shadows (opaque canvas, card VM).
// Ba chấm chờ. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 2;
let cycle = 3450;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift

// Filled circular sections, drawing each scan line once.
function disc(x: int, y: int, r: int, c: color) {
  let a = r;
  let b = 0;
  while (b <= r) {
    while (a*a + b*b > r*r + r/2) { a--; }
    fill(x-a,y+b,2*a+1,1,c);
    if (b > 0) { fill(x-a,y-b,2*a+1,1,c); }
    b++;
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
  let shade = T == 0 ? #0b2745 : (T == 1 ? #401706 : (T == 2 ? #321550 : #0c312f));
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));

  let r = max(2,R/4);
  for (i in 0..3) {
    let x = X+(i-1)*min(W/4,R+4);
    let u = (phase+4096-i*720)%4096;
    let lift = u<2048 ? sn(u*180/2048,R) : 0;
    let y = Y+R/2-lift;
    let foot = max(2,r-lift/7);
    fill(x-foot,y+lift+r+3,2*foot+1,2,shade);
    disc(x,y,r,lift > R/3 ? ink : low);
    disc(x-r/3,y-r/3,max(1,r/3),hot);
  }
}
