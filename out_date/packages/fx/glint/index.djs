// fx/glint 0.1.0: A traveling diagonal glint refracted into twin rails and four-pointed stars (opaque canvas, card VM).
// Lóe cạnh kính. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 1;
let cycle = 7200;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift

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
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));

  let rail = R/2;
  let left = W/12;
  let right = W-left;
  let mover = left+(right-left)*(2048-abs(phase-2048))/2048;
  for (k in 0..2) {
    let y = Y-rail+2*rail*k;
    let x = mover+(k==0 ? rail/2 : 0-rail/2);
    fill(left,y,right-left,1,shade);
    fill(x-R,y,2*R,1,low);
    fill(x-R/2,y,R,1,ink);
    bolt(x,y,3+abs(sn(A*3+90*k,5)),ink,hot);
  }
  for (i in 0..2*rail) {
    fill(mover+rail/2-i/2,Y-rail+i,3,1,low);
    pixel(mover+rail/2-i/2,Y-rail+i,hot);
  }
}
