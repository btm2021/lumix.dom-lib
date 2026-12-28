// fx/gift-open 0.1.0: Ribboned box opening to release a growing burst of five glints (opaque canvas, card VM).
// Hộp quà bật nắp. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 2;
let cycle = 6800;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift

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

// Four-point optical glint.
function bolt(x: int, y: int, r: int, c: color, light: color) {
  fill(x-r,y,2*r+1,1,c);
  fill(x,y-r,1,2*r+1,c);
  fill(x-1,y-1,3,3,light);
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
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let b = R*2/3;
  let u = max(0,sn(A,R*3/5));
  let y = Y+R/5;
  fill(X-b,y,2*b,b,low);
  box(X-b,y,2*b,b,ink);
  fill(X-b/6,y,max(2,b/3),b,hot);
  if (u>3) {
    for (i in 0..5) {
      let a = 192+i*38;
      let x = X+sn(a+90,u*2);
      let py = y+sn(a,u);
      bolt(x,py,max(2,u/5),pop,hot);
    }
  }
  let top = y-u-5;
  fill(X-b-2,top,2*b+4,6,ink);
  fill(X-b/6,top,max(2,b/3),6,hot);
  rim(X-b/4,top-b/4,b/4,pop);
  rim(X+b/4,top-b/4,b/4,pop);
  disc(X,top,2,hot);
}
