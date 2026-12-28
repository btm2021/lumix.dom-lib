// fx/train-route 0.1.0: Animated metro train making four stops along a station line (opaque canvas, card VM).
// Tàu điện bốn ga. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 0;
let cycle = 13800;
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
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let margin = min(W/5,22);
  let length = max(3,W-2*margin);
  let u = 6*phase/4096;
  let rem = 6*phase%4096;
  let travel = min(4096,max(0,(rem-700)*4096/3050));
  let pos = u*4096+travel;
  if (pos>12288) { pos=24576-pos; }
  let x = margin + pos*length/12288;
  let baseY = Y+R/3;
  fill(margin,baseY,length,2,low);
  for (i in 0..4) {
    let station = margin+i*length/3;
    disc(station,baseY,3,abs(station-x)<4 ? pop : ink);
    pixel(station,baseY,hot);
  }
  let car = clamp(W/14,6,18);
  for (j in 0..2) {
    let px = x+(j-1)*(car+2);
    fill(px,baseY-15,car,9,ink);
    fill(px+1,baseY-17,car-2,2,hot);
    fill(px+1,baseY-13,car-2,4,shade);
    fill(px+car/2,baseY-13,1,4,hot);
    disc(px+2,baseY-5,1,pop);
    disc(px+car-3,baseY-5,1,pop);
  }
}
