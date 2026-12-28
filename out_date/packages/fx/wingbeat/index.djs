// fx/wingbeat 0.1.0: A butterfly with two pairs of folding, patterned wings flying on a slow arc (opaque canvas, card VM).
// Cánh bướm. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 2;
let cycle = 8400;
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
  let A = phase * 360 / 4096;
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let x = X + sn(A,min(W/5,R));
  let y = Y + sn(2*A,R/6);
  let open = R*2/3+sn(3*A,R/3);
  for (j in 0..2) {
    let side = 2*j-1;
    for (k in 1..open) {
      let t = k*180/open;
      let span = max(1,sn(t,2*R/5));
      let xx = x+side*k;
      let top = y-k*R/2/open;
      fill(xx,top-span,1,span+max(1,span/3),ink);
      fill(xx,top-span,1,2,hot);
      let bottom = y+k*R/3/open;
      fill(xx,bottom-span/4,1,span,low);
    }
    disc(x+side*open*2/3,y-R/3,max(1,open/7),pop);
    disc(x+side*open/2,y+R/3,2,ink);
    line(x,y-R/3,x+side*5,y-R/2,hot);
  }
  fill(x-1,y-R/3,3,R*2/3,hot);
  disc(x,y-R/3,2,pop);
}
