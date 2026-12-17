// fx/heartbeat 0.1.0: ECG trace with a bright moving lead and a fading persistence sweep (opaque canvas, card VM).
// Nhịp tim. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 3;
let cycle = 6500;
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

  let span = max(2,min(W,384));
  let lead = phase*span / 4096;
  let last = Y;
  for (x in 0..span) {
    let t = x*180/span%60;
    let a = max(0, 4-abs(t-8));
    a -= 3*max(0, 2-abs(t-16));
    a += 8*max(0, 3-abs(t-20));
    a -= 4*max(0, 3-abs(t-25));
    a += max(0, 6-abs(t-36));
    let y = Y-R*a/29;
    let age = (lead + span - x)%span;
    let x0 = (W-span)/2 + x;
    fill(x0,min(y,last),1,abs(y-last)+2,age < 5 ? hot : (age < span/5 ? ink : (age < span/2 ? low : shade)));
    if (lead == x) { disc(x0,y,3,hot); }
    last = y;
  }
}
