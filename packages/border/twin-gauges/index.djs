// border/twin-gauges 0.1.0: Two split gauges grow in opposite directions as peak markers linger and recede along an opaque LED border.
// Draw under other content: the LED canvas has an opaque black centre.

let W = 192;
let H = 64;
let P = 512;
let palette = 2;
let duration = 8300;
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

/** Two split gauges grow in opposite directions as peak markers linger and recede along an opaque LED border. */
export function paint() {
  let i = 0;
  let half = P / 2;
  while (i < 2) {
    let t = (phase + i * 155) % 512;
    let origin = W / 2;
    let extent = half - 12;
    let amount = extent / 5 + muldiv(4 * extent / 5, 256 - abs(t - 256), 256);
    let peak = extent / 5 + muldiv(4 * extent / 5, min(256, min(t, (512 - t) * 2)), 256);
    let j = 0;
    while (j < 24) {
      let a = muldiv(j, extent, 24);
      let b = muldiv(j + 1, extent, 24);
      let x = i == 0 ? origin + 6 + a : origin - 6 - b;
      let shade = a >= amount ? 1 : j < 12 ? 3 : j < 19 ? 4 : 5;
      strip(x, max(2, b - a - 2), 1, 4, shade);
      j++;
    }
    let mark = i == 0 ? origin + 6 + peak : origin - 6 - peak;
    strip(mark - 1, 3, 0, 6, 6);
    i++;
  }
  strip(W / 2 - 3, 6, 0, 6, 4);
  strip(W / 2 + half - 3, 6, 0, 6, 2);
}
