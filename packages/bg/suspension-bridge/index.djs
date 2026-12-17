// bg/suspension-bridge 0.1.0: A suspension bridge with two towers, illuminated cables and passing traffic.
let W = 192;
let H = 64;
let cycle = 14600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #080c24 : (k < 2 ? #101c48 : #282c74)) : (k < 4 ? #3848ac : (k < 5 ? #4894cc : #8ce4e8)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #082438 : #10446c)) : (k < 4 ? #1860a0 : (k < 5 ? #448cc0 : #90d4ec)); }
  return k < 3 ? (k < 1 ? #180c1c : (k < 2 ? #341424 : #602434)) : (k < 4 ? #943428 : (k < 5 ? #d47028 : #f8bc50));
}

/** Initialise the opaque layer from the canvas size and its Studio controls. */
export function setup(w: int, h: int, tone: int, period: int) {
  W = max(1, w);
  H = max(1, h);
  ink = clamp(tone, 0, 2);
  cycle = clamp(period, 3600, 24000);
  elapsed = 0;
  phase = 0;
}

/** Quantise time to 40 ms so an unchanged phase need not redraw. */
export function step(dt: time) {
  elapsed = (elapsed + clamp(int(dt), 0, 100)) % cycle;
  phase = muldiv(elapsed / 40, 14400, cycle);
}

/** Called from the canvas draw() only. */
export function paint() {
  let deck = H * 3 / 4;
  let x = 0;
  while (x < W) {
    let a = abs(2 * x - W);
    let d = clamp(100 * a / max(1, W), 0, 100);
    let v = d < 60 ? d : 120 - d;
    let y = deck - 7 - (v * v * H / 7200);
    fill(x, y, 3, 2, shade(3));
    if (x % 9 == 0) {
      fill(x, y + 2, 1, max(1, deck - y - 2), shade(2));
      fill(x, y, 2, 2, shade(5));
    }
    x += 3;
  }
  let i = 0;
  while (i < 2) {
    let tower = (1 + i * 3) * W / 5;
    fill(tower - 3, H / 8, 7, H, shade(2));
    fill(tower - 2, H / 8, 2, H, shade(3));
    fill(tower - 2, H / 8 - 2, 4, 2, #f45c38);
    i++;
  }
  fill(0, deck, W, 5, shade(1));
  fill(0, deck + 2, W, 1, shade(3));
  let n = 0;
  while (n < 5) {
    let p = (phase * W / 360 + n * 41) % W;
    fill(p, deck - 2, 4, 2, #fcac48);
    fill(W - p - 3, deck + 3, 3, 2, #d04830);
    fill(p, H - 4 - n % 3, 8, 1, shade(3));
    n++;
  }
}
