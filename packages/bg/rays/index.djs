// bg/rays 0.1.0: Nine broad sunbeams turning through a precomputed angle field.
let W = 192;
let H = 64;
let cycle = 16600;
let elapsed = 0;
let phase = 0;
let ink = 0;

// The canvas is indexed: select only literal colours, darkest to lightest.
function shade(k: int): color {
  if (ink == 0) { return k < 3 ? (k < 1 ? #180c1c : (k < 2 ? #341424 : #602434)) : (k < 4 ? #943428 : (k < 5 ? #d47028 : #f8bc50)); }
  if (ink == 1) { return k < 3 ? (k < 1 ? #100c30 : (k < 2 ? #241048 : #401870)) : (k < 4 ? #68349c : (k < 5 ? #b450b8 : #f8a0b0)); }
  return k < 3 ? (k < 1 ? #041020 : (k < 2 ? #08243c : #0c4060)) : (k < 4 ? #106878 : (k < 5 ? #24a8a0 : #a8d878));
}

let wheel: byte[384];

/** Initialise the opaque layer from the canvas size and its Studio controls. */
export function setup(w: int, h: int, tone: int, period: int) {
  W = max(1, w);
  H = max(1, h);
  ink = clamp(tone, 0, 2);
  cycle = clamp(period, 3600, 24000);
  elapsed = 0;
  phase = 0;
  // Octant approximation. Relative cell centres avoid a divide by zero.
  let i = 0;
  while (i < 384) {
    let dx = (i % 32) * 2 - 31;
    let dy = (i / 32) * 2 - 11;
    let ax = abs(dx);
    let ay = abs(dy);
    let deg = ax > ay ? 45 * ay / ax : 90 - 45 * ax / ay;
    if (dx < 0) { deg = 180 - deg; }
    if (dy < 0) { deg = 360 - deg; }
    wheel[i] = deg % 40;
    i++;
  }
}

/** Quantise time to 40 ms so an unchanged phase need not redraw. */
export function step(dt: time) {
  elapsed = (elapsed + clamp(int(dt), 0, 100)) % cycle;
  phase = muldiv(elapsed / 40, 14400, cycle);
}

/** Called from the canvas draw() only. */
export function paint() {
  let r = 0;
  while (r < 12) {
    let y = r * H / 12;
    let x = 0;
    let c = 0;
    let old = -1;
    while (c < 32) {
      let dist = abs(((wheel[r * 32 + c] + phase) % 40) - 20);
      let band = dist < 4 ? 3 : (dist < 8 ? 2 : (dist < 14 ? 1 : 0));
      if (band != old) {
        let endx = c * W / 32;
        if (endx > x) { fill(x, y, endx - x, (r + 1) * H / 12 - y, shade(old)); }
        x = endx;
        old = band;
      }
      c++;
    }
    fill(x, y, W - x, (r + 1) * H / 12 - y, shade(old));
    r++;
  }
}
