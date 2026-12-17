// fx/arrow-flow 0.1.0: Marching chevrons with a traveling highlight and reversible direction (opaque canvas, card VM).
// Dẫn lối. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 1;
let cycle = 4500;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift
let direct = 0;


/** Size in pixels, period in milliseconds, tintv selects Tint. */
export function setup(w: int, h: int, period: int, tintv: int, direction: int) {
  W = max(1, w);
  H = max(1, h);
  T = clamp(tintv, 0, 3);
  cycle = clamp(period, 2200, 14000);
  elapsed = 0;
  phase = 0;
  direct = clamp(direction,0,1);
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
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));

  let half = max(3, R*3/5);
  let pitch = max(12,half*2);
  let start = phase*pitch*2/4096 - 2*pitch;
  let x = start;
  while (x<W+pitch) {
    let delta = abs((x+2*W)%W - W*phase/4096);
    let d = min(delta, W-delta);
    let tone = d<pitch ? hot : (d<2*pitch ? ink : low);
    let k = 0;
    while (k<half) {
      let u = x+k;
      if (direct==1) { u = W-u-1; }
      fill(u,Y-half+k,1,5,tone);
      fill(u,Y+half-k-4,1,5,tone);
      k++;
    }
    x += pitch;
  }
}
