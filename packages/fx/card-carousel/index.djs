// fx/card-carousel 0.1.0: Three illustrated cards exchanging front and back positions in a horizontal carousel (opaque canvas, card VM).
// Vòng xoay thẻ. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 2;
let cycle = 13500;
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

  for (z in 0..6) {
    for (i in 0..3) {
      let a = A+120*i;
      let depth = sn(a+90,30);
      if (clamp((depth+30)/10,0,5)==z) {
        let x = X+sn(a,min(W/3,2*R));
        let y = Y+depth/6;
        let r = max(3,(60+depth)*R/120);
        fill(x-r,y-r*2/3,2*r,4*r/3,shade);
        box(x-r,y-r*2/3,2*r,4*r/3,z>3 ? hot : low);
        if (i==0) { rim(x,y,r/3,ink); }
        if (i==1) {
          fill(x-r/3,y-1,2*r/3,3,pop);
          fill(x-1,y-r/3,3,2*r/3,pop);
        }
        if (i==2) {
          for (k in 0..4) {
            let b = 90*k;
            line(x+sn(b,r/3),y+sn(b+90,r/3),x+sn(b+90,r/3),y+sn(b+180,r/3),hot);
          }
        }
      }
    }
  }
}
