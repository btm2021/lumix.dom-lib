// fx/progress-bar 0.1.0: Segmented progress with a bright leading cap, charge pause and smooth discharge (opaque canvas, card VM).
// Thanh tích năng lượng. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 3;
let cycle = 7000;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift

function box(x: int, y: int, w: int, h: int, c: color) {
  fill(x,y,w,1,c); fill(x,y+h-1,w,1,c);
  fill(x,y,1,h,c); fill(x+w-1,y,1,h,c);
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
  let shade = T == 0 ? #0b2745 : (T == 1 ? #401706 : (T == 2 ? #321550 : #0c312f));
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let left = W/10;
  let wide = max(8,W-2*left);
  let level = min(4096,min(phase*4096/3000,(4096-phase)*4096/780));
  let head = level*wide/4096;
  let size = max(3,R/3);
  box(left-3,Y-size-3,wide+6,2*size+6,low);
  let cell = max(3,wide/16);
  let x = 0;
  while (x<wide) {
    let w = min(cell-1,wide-x);
    fill(left+x,Y-size,w,2*size,shade);
    if (x<head) { fill(left+x,Y-size,min(w,head-x),2*size,head-x<cell*2 ? hot : ink); }
    x += cell;
  }
  fill(left+head-1,Y-size-1,2,2*size+2,pop);
}
