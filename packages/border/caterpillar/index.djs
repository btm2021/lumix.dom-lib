// border/caterpillar 0.1.0: Segmented caterpillars inch forward by lifting their middle, then pulling the tail on an opaque LED border.
// Draw under other content: the LED canvas has an opaque black centre.

let W = 192;
let H = 64;
let P = 512;
let palette = 2;
let duration = 11900;
let back = false;
let elapsed = 0;
let phase = 0;  // 0..511, independent of frame rate

/** Use the canvas dimensions, colourway 0..3, cycle length in ms, then 0 forward or 1 reverse. */
export function setup(w: int, h: int, theme: int, period: int, reverse: int) {
  W = max(16, w);
  H = max(16, h);
  P = 2 * (W + H);
  palette = clamp(theme, 0, 3);
  duration = clamp(period, 3200, 18000);
  back = reverse != 0;
  elapsed = 0;
  phase = 0;
}

/** Advance a bounded clock. Reverse traverses the same poses in reverse order. */
export function step(dt: time) {
  elapsed = (elapsed + clamp(int(dt), 0, 100)) % duration;
  let t = back ? (duration - elapsed) % duration : elapsed;
  phase = muldiv(t, 512, duration);
}

// The canvas palette has to be known at compile time: rail, shadow, body, light, accent, tip.
function ink(k: int): color {
  if (palette == 0) {
    return k < 2 ? #082443 : k == 2 ? #07538c : k == 3 ? #078da0 : k == 4 ? #13e2eb : k == 5 ? #ffad27 : #dfffff;
  }
  if (palette == 1) {
    return k < 2 ? #351122 : k == 2 ? #7f182a : k == 3 ? #da3c19 : k == 4 ? #ff941e : k == 5 ? #ffdc46 : #fff4be;
  }
  if (palette == 2) {
    return k < 2 ? #102b26 : k == 2 ? #126342 : k == 3 ? #18a367 : k == 4 ? #31ef96 : k == 5 ? #c1ef36 : #e5ffe4;
  }
  return k < 2 ? #260f49 : k == 2 ? #5d2b99 : k == 3 ? #ae33a6 : k == 4 ? #fc59a3 : k == 5 ? #4acbff : #ffe8fc;
}

// Split one continuous run at the corners. Each inset uses the same reference points
// on the outside edge; shortening each side keeps the inner lanes inside the canvas.
function strip(at: int, span: int, inset: int, depth: int, tone: int) {
  let pos = at % P;
  if (pos < 0) { pos += P; }
  let left = min(P, span);
  let c = ink(tone);
  while (left > 0) {
    let second = pos >= W + H;
    let loc = second ? pos - W - H : pos;
    let vert = loc >= W;
    let start = vert ? loc - W : loc;
    let side = vert ? H : W;
    let runlen = min(left, side - start);
    let inner = side - 2 * inset;
    let a = muldiv(start, inner, side);
    let b = muldiv(start + runlen, inner, side);
    if (b > a) {
      let v = inset + (second ? inner - b : a);
      if (vert) { fill(second ? inset : W - inset - depth, v, depth, b - a, c); }
      else { fill(v, second ? H - inset - depth : inset, b - a, depth, c); }
    }
    left -= runlen;
    pos = (pos + runlen) % P;
  }
}

/** Segmented caterpillars inch forward by lifting their middle, then pulling the tail on an opaque LED border. */
export function paint() {
  strip(0, P, 5, 1, 2);
  let leaf = 0;
  while (leaf < 12) {
    let x = muldiv(leaf, P, 12);
    strip(x, 5, 3, 2, 2);
    strip(x + 3, 4, 1, 2, 3);
    leaf++;
  }
  let stepNo = phase / 64;
  let u = phase % 64;
  let i = 0;
  while (i < 3) {
    let origin = i * P / 3 + muldiv(stepNo, P, 24);
    let stride = muldiv(stepNo + 1, P, 24) - muldiv(stepNo, P, 24);
    let leg = min(13, stride);
    let base = origin + muldiv(stride - leg, u, 64);
    let head = base + muldiv(leg, max(0, u - 32), 32);
    let tail = base - 24 + muldiv(leg, min(32, u), 32);
    let h = (32 - abs(u - 32)) / 8;
    let j = 0;
    while (j < 6) {
      let pos = tail + muldiv(j, head - tail, 6);
      let lift = muldiv(h, min(j, 6 - j), 3);
      strip(pos, 3, 4 - lift, 2, j % 2 == 0 ? 4 : 3);
      j++;
    }
    strip(head, 5, 2, 4, 5);
    strip(head + 3, 2, 2, 2, 6);
    i++;
  }
}
