// fx/sparkle 1.0.0: twinkling glints that appear at random places, swell and fade. Technique: a pool of sparks
// with a life cycle; brightness follows a triangle envelope and is applied with mix(); bright sparks grow a plus
// shaped glint (two 3 px bars) at the top of their envelope.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
// paint() never clears: it is an overlay. Draw a background (a bg/* package or clear()) before it.

const MAXN = 48;

let W = 192;
let H = 64;
let n = 20;
let col: color = #fff2a0;
let life = 900;          // ms, mean life of a spark
let xs: int[48];
let ys: int[48];
let ag: int[48];         // age, ms (negative: waiting to appear)
let lf: int[48];         // life, ms
let cs: color[48];       // centre colour this frame (computed in step)
let ar: color[48];       // arm colour this frame
let big: bool[48];       // arms drawn this frame

function spawn(i: int) {
  xs[i] = 1 + rand(max(1, W - 2));
  ys[i] = 1 + rand(max(1, H - 2));
  lf[i] = life / 2 + rand(life);
  ag[i] = 0 - rand(life / 3);
}

/**
 * Starts the sparkles. Call once from init().
 * w, h: canvas size in px (cv.w, cv.h). count: sparks alive at once, 1..48 (default 16).
 * c: glint colour (default #fff2a0). ms: mean life of one spark in ms, 200..5000 (default 900).
 * Cost at 192x64: about 85 steps per spark per frame (16 sparks: ~1500 steps, plus your clear(): 776).
 */
export function setup(w: int, h: int, count: int, c: color, ms: int) {
  W = max(3, w);
  H = max(3, h);
  n = clamp(count, 1, MAXN);
  col = c;
  life = clamp(ms, 200, 5000);
  let i = 0;
  while (i < n) { spawn(i); i++; }
}

/** Ages every spark by dt (ms); computes its colour for paint(); a finished spark moves to a new place. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ag[i] += d;
    if (ag[i] >= lf[i]) { spawn(i); }
    let a = max(0, ag[i]);
    let k = min(256, (a * 2 < lf[i] ? a * 768 / lf[i] : (lf[i] - a) * 768 / lf[i]));   // 0..256, flat top
    cs[i] = mix(#000000, col, fix(k) / 256);
    big[i] = k > 200;
    ar[i] = mix(#000000, col, fix(k - 128) / 256);
    i++;
  }
}

/** Draws every visible spark: one pixel, plus two dimmer 3 px bars when it is near full brightness. */
export function paint() {
  let i = 0;
  while (i < n) {
    if (ag[i] > 0) {
      if (big[i]) {
        fill(xs[i] - 1, ys[i], 3, 1, ar[i]);
        fill(xs[i], ys[i] - 1, 1, 3, ar[i]);
      }
      pixel(xs[i], ys[i], cs[i]);
    }
    i++;
  }
}
