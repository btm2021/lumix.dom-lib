// fx/tape-reel 0.1.0: A cassette window with moving tape, rotating hubs and transferring reels (opaque canvas, card VM).
// Băng cassette. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 1;
let cycle = 11500;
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

// Midpoint circle, mirrored octants.
function rim(x: int, y: int, r: int, c: color) {
  let a = r;
  let b = 0;
  let err = 1 - r;
  while (a >= b) {
    pixel(x+a,y+b,c); pixel(x+a,y-b,c); pixel(x-a,y+b,c); pixel(x-a,y-b,c);
    pixel(x+b,y+a,c); pixel(x+b,y-a,c); pixel(x-b,y+a,c); pixel(x-b,y-a,c);
    b++;
    if (err < 0) { err += 2*b+1; }
    else { a--; err += 2*(b-a)+1; }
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
  let X = W / 2;
  let Y = H / 2;
  let R = max(2, min(30, min(W, H) / 2 - 2));
  let A = phase * 360 / 4096;
  let shade = T == 0 ? #0b2745 : (T == 1 ? #401706 : (T == 2 ? #321550 : #0c312f));
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let r = min(R*2/3,max(4,W/6));
  box(X-3*r,Y-r-5,6*r+1,2*r+10,low);
  box(X-3*r+2,Y-r-3,6*r-3,2*r+6,shade);
  fill(X-r*2,Y+r,4*r,2,ink);
  for (i in 0..2) {
    let x = X+(i==0 ? 0-r*3/2 : r*3/2);
    let s = sn(A+90,r/4);
    let radius = 3*r/4+(i==0 ? s : 0-s);
    disc(x,Y,radius,shade);
    rim(x,Y,radius,ink);
    line(x-radius,Y+r/4,x-r/2,Y+r,low);
    line(x+radius,Y+r/4,x+r/2,Y+r,low);
    disc(x,Y,r/3,low);
    for (j in 0..3) {
      let a = 2*abs(A-180)+120*j;
      fill(x+sn(a+90,r/4)-1,Y+sn(a,r/4)-1,3,3,hot);
    }
  }
  let dist = abs(A-180)*12/180;
  for (k in 0..4) {
    fill(X-r+((k*12+dist) % max(1,2*r)),Y+r,3,2,pop);
  }
}
