// fx/audio-scope 0.1.0: Twin modulated waveforms, center reticle and calibrated oscilloscope ticks (opaque canvas, card VM).
// Máy hiện sóng. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 3;
let cycle = 7900;
let elapsed = 0;
let phase = 0;  // 0..4095, wraps without accumulating drift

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
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let span = max(4,min(W,280));
  let start = (W-span)/2;
  fill(start,Y,span,1,shade);
  for (i in 0..17) {
    fill(start+i*(span-1)/16,Y-2,1,5,low);
  }
  let oldA = Y;
  let oldB = Y;
  let k = 0;
  while (k<span) {
    let wave = k*720/span;
    let env = R/2 + sn(wave/2-A,R/4);
    let a = Y + sn(wave+A,env);
    let b = Y - sn(wave*3/2-A,env/2);
    if (k==0) { oldA=a; oldB=b; }
    fill(start+k,min(b,oldB),2,1+abs(b-oldB),pop);
    fill(start+k,min(a,oldA),2,2+abs(a-oldA),ink);
    oldA = a; oldB = b;
    k += 2;
  }
}
