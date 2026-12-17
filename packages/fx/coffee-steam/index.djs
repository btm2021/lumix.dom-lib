// fx/coffee-steam 0.1.0: Three tapering steam curls rising over a ceramic coffee cup and saucer (opaque canvas, card VM).
// Tách cà phê nóng. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 1;
let cycle = 5900;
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

  let r = R*3/5;
  let top = Y-1;
  rim(X+r,top+r/3,r/3,ink);
  rim(X+r,top+r/3,r/3-1,low);
  let row = 0;
  while (row<r) {
    let q = r-row*row/max(1,3*r);
    fill(X-q,top+row,2*q+1,1,ink);
    fill(X-q+3,top+row,3,1,hot);
    row++;
  }
  fill(X-r,top,2*r+1,2,low);
  fill(X-r-5,top+r+2,2*r+11,2,hot);
  fill(X-r+2,top+r+4,2*r-3,2,low);
  for (j in 0..3) {
    let x = X+(j-1)*r/2;
    for (k in 1..13) {
      let xx = x+sn(k*27+A+j*63,3);
      fill(xx,Y-3-k*R/14,2,3,k<5 ? hot : (k<9 ? ink : low));
    }
  }
}
