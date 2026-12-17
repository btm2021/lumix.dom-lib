// fx/equalizer 0.1.0: Segmented music level bars with seeded dynamics and slowly falling peak markers (opaque canvas, card VM).
// Cột nhạc giữ đỉnh. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 0;
let cycle = 5600;
let bands = 20;
let meter: int[24];
let peak: int[24];
let waitMs = 0;


/** Size in pixels, period in milliseconds, tintv selects Tint. */
export function setup(w: int, h: int, period: int, tintv: int, count: int) {
  W = max(1, w);
  H = max(1, h);
  T = clamp(tintv, 0, 3);
  cycle = clamp(period, 2200, 14000);
  bands = clamp(count, 6, 24);
  waitMs = 0;
  for (i in 0..bands) { meter[i] = 18+rand(50); peak[i] = meter[i]; }
}

/** Advance on the app clock, ignoring stalls beyond 100 ms. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  waitMs += d*32;
  while (waitMs >= cycle) {
    waitMs -= cycle;
    for (i in 0..bands) {
      let target = 18+rand(75);
      meter[i] = (meter[i]+2*target)/3;
      peak[i] = max(meter[i],peak[i]-5);
    }
  }
}

/** Draw from current state, without clearing unrelated pixels explicitly. */
export function paint() {
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let rows = min(14,max(3,(H-6)/4));
  for (i in 0..bands) {
    let x = i*W/bands;
    let wid = max(1,(i+1)*W/bands-x-2);
    let top = max(1,meter[i]*rows/100);
    for (k in 0..top) {
      fill(x+1,H-5-k*4,wid,3,k<rows/3 ? low : (k<rows*2/3 ? ink : hot));
    }
    fill(x+1,H-8-peak[i]*rows/100*4,wid,2,pop);
  }
}
