// fx/double-helix 0.1.0: Two twisting strands with alternating near and far beads linked by paired rungs (opaque canvas, card VM).
// Xoắn kép. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 0;
let cycle = 5400;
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
  let Y = H / 2;
  let R = max(2, min(30, min(W, H) / 2 - 2));
  let A = phase * 360 / 4096;
  let shade = T == 0 ? #0b2745 : (T == 1 ? #401706 : (T == 2 ? #321550 : #0c312f));
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let n = clamp(W/6,10,42);
  for (i in 0..n) {
    let x = (i*2+1)*W/(2*n);
    let a = A+i*720/n;
    let dy = sn(a,3*R/4);
    let z = sn(a+90,10);
    fill(x-1,Y-abs(dy),2,abs(dy)*2+1,shade);
    if (z>=0) {
      disc(x,Y-dy,1,low);
      disc(x,Y+dy,z>5 ? 3 : 2,ink);
    } else {
      disc(x,Y+dy,1,low);
      disc(x,Y-dy,z<0-5 ? 3 : 2,pop);
    }
  }
}
