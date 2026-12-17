// fx/newton-cradle 0.1.0: Five suspended balls passing a swing from side to side (opaque canvas, card VM).
// Con lắc Newton. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 0;
let cycle = 5300;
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
  let shade = T == 0 ? #0b2745 : (T == 1 ? #401706 : (T == 2 ? #321550 : #0c312f));
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let r = min(W/17,max(2,R/5));
  let anchor = Y-R*2/3;
  let length = R;
  let swing = sn(A,48);
  fill(X-6*r,anchor-2,12*r,2,low);
  for (i in 0..5) {
    let x0 = X+(i-2)*2*r;
    let a = i==0 ? min(0,swing) : (i==4 ? max(0,swing) : 0);
    let x = x0+sn(a,length);
    let y = anchor + sn(a+90,length);
    line(x0-2,anchor,x,y,low);
    line(x0+2,anchor,x,y,shade);
    disc(x,y,r,a==0 ? ink : pop);
    disc(x,y,max(1,r-2),low);
    fill(x-r/2,y-r/2,2,2,hot);
  }
  fill(X-6*r,Y+R*3/4,12*r,2,shade);
}
