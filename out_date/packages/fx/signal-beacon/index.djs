// fx/signal-beacon 0.1.0: A stylized transmitter radiating paired, sequentially lit signal arcs (opaque canvas, card VM).
// Trạm phát sóng. Place the canvas behind text.
export enum Tint { lagoon, honey, orchid, spring }

let W = 192;
let H = 64;
let T = 0;
let cycle = 3800;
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
  let low = T == 0 ? #115e80 : (T == 1 ? #983b0b : (T == 2 ? #7039b3 : #0c704c));
  let ink = T == 0 ? #1fc4df : (T == 1 ? #f7a221 : (T == 2 ? #d754ee : #43d691));
  let hot = T == 0 ? #c0ffff : (T == 1 ? #fff5a1 : (T == 2 ? #ffdbff : #dcffb6));
  let pop = T == 0 ? #ff9152 : (T == 1 ? #fc5868 : (T == 2 ? #55eced : #ffca42));

  let y = Y-R/4;
  let active = phase*5/4096;
  for (j in 0..3) {
    let r = R*(j+2)/4;
    for (side in 0..2) {
      let prevX = X+sn(180*side+42,r);
      let prevY = y+sn(180*side-48,r);
      for (k in 1..13) {
        let b = 180*side-48+k*8;
        let x = X+sn(b+90,r);
        let yy = y+sn(b,r);
        let c = active==j ? hot : (active==j+1 ? ink : low);
        line(prevX,prevY,x,yy,c);
        line(prevX+1,prevY,x+1,yy,c);
        prevX = x; prevY = yy;
      }
    }
  }
  line(X,y,X-R/4,Y+R*3/4,ink);
  line(X,y,X+R/4,Y+R*3/4,ink);
  fill(X-R/4,Y+R*3/4,R/2+1,2,ink);
  disc(X,y,max(2,R/6),pop);
  disc(X,y,2,hot);
}
