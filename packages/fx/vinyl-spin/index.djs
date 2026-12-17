// fx/vinyl-spin 0.1.0: Turning vinyl platter with twin moving specular arcs, cue mark and tonearm (opaque canvas, card VM).
// Đĩa than. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 2;
let cycle = 6500;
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

  let r = R*9/10;
  let x = X-r/4;
  rim(x,Y,r,ink);
  rim(x,Y,4*r/5,low);
  rim(x,Y,3*r/5,shade);
  for (j in 0..2) {
    for (i in 0..11) {
      let b = A+j*180+i*3;
      line(x+sn(b+90,r/2),Y+sn(b,r/2),x+sn(b+90,r-2),Y+sn(b,r-2),i<3 ? ink : low);
    }
  }
  disc(x,Y,r/3,pop);
  disc(x,Y,2,hot);
  disc(x+sn(A,r/4),Y+sn(A+90,r/4),1,shade);
  let ax = x+r+4;
  let ay = Y-2*r/3;
  line(ax,ay,ax-3,Y+2,hot);
  line(ax-3,Y+2,x+r/2,Y+r/3,hot);
  disc(ax,ay,3,low);
  fill(x+r/2-1,Y+r/3-1,5,3,ink);
}
