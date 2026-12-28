// fx/pulse-ring 0.1.0: Three circular radio pulses fading outwards around a breathing transmitter (opaque canvas, card VM).
// Xung lan tâm. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 2;
let cycle = 4900;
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
  let shade = T == 0 ? #0b2745 : (T == 1 ? #401706 : (T == 2 ? #321550 : #0c312f));
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));

  for (i in 0..3) {
    let u = (phase*3 + i*4096)%12288;
    let r = 2 + u*(R-2)/12288;
    rim(X,Y,r,u<4000 ? ink : (u<8800 ? low : shade));
    if (u<5200) { rim(X,Y,r+1,low); }
  }
  let peak = 2 + (4096-(phase*3%4096))*R/24576;
  disc(X,Y,peak,ink);
  disc(X,Y,max(1,peak/2),hot);
}
