// lumix/layout 0.1.0: frame-aware boxes for any panel size: the K1..K7 frame of a panel (same rule as css.py and
// scene.frame), golden-ratio (phi) splits, the standard slots of a sign, and equal columns / rows with gaps.
// Pure integer functions: called with constants (scene.w, scene.h, numbers) the card compiler evaluates them at
// compile time (no cost on the card). Modules cannot read scene.w / scene.h: pass them.
//
// Slots (gap g between parts):
//   wide frames K1..K4 (w:h >= 2:1)   | main (phi of the width) | side |       head = top of main (h - phi(h)),
//   square and tall frames K5..K7       main = top phi of the height, side = the rest under it   body = main under head
//   K1 (>= 6:1, e.g. 256x32) has no room for a head: head = main, body = main.

/** The slots a sign is cut into. */
export enum Slot { full, main, side, head, body }

/** Frame number 1..7 of a w x h panel (K1 >= 6:1 ... K7 <= 1:3): nearest ratio on a log scale. */
export function frame_of(w: int, h: int): int {
  let a = w * w;
  let b = h * h;
  if (a >= 24 * b) { return 1; }
  if (a >= 12 * b) { return 2; }
  if (a >= 6 * b) { return 3; }
  if (a >= 2 * b) { return 4; }
  if (2 * a >= b) { return 5; }
  if (6 * a >= b) { return 6; }
  return 7;
}

/** Larger golden part of n: n * 0.618, rounded down. */
export function phi(n: int): int { return n * 618 / 1000; }

/** Smaller golden part of n (n - phi(n)). */
export function phi_minor(n: int): int { return n - phi(n); }

// main's height: the whole height when the cut is across the width (K1..K4), else the larger golden part
function main_h(k: int, h: int, g: int): int { return k <= 4 ? h : phi(h - g); }

/** Left edge of slot s in a w x h area with gap g between parts. */
export function slot_x(s: Slot, w: int, h: int, g: int): int {
  if (s == Slot.side && frame_of(w, h) <= 4) { return phi(w - g) + g; }
  return 0;
}

/** Top edge of slot s. */
export function slot_y(s: Slot, w: int, h: int, g: int): int {
  let k = frame_of(w, h);
  if (s == Slot.side && k > 4) { return phi(h - g) + g; }
  if (s == Slot.body && k > 1) { return phi_minor(main_h(k, h, g) - g) + g; }  // main is at the top
  return 0;
}

/** Width of slot s. */
export function slot_w(s: Slot, w: int, h: int, g: int): int {
  if (s == Slot.full || frame_of(w, h) > 4) { return w; }
  if (s == Slot.side) { return w - g - phi(w - g); }
  return phi(w - g);
}

/** Height of slot s. */
export function slot_h(s: Slot, w: int, h: int, g: int): int {
  let k = frame_of(w, h);
  let mh = main_h(k, h, g);
  switch (s) {
    case Slot.full: return h;
    case Slot.main: return mh;
    case Slot.side: return k <= 4 ? h : h - g - mh;
    case Slot.head: return k == 1 ? mh : phi_minor(mh - g);
    case Slot.body: return k == 1 ? mh : mh - g - phi_minor(mh - g);
  }
  return 0;
}

/** Width of each of n equal columns across w with gap g (the last column takes the remainder: col_last_w). */
export function col_w(n: int, w: int, g: int): int { return (w - g * (max(1, n) - 1)) / max(1, n); }

/** Left edge of column i of n across w with gap g. */
export function col_x(i: int, n: int, w: int, g: int): int { return i * (col_w(n, w, g) + g); }

/** Width of the last column, which also takes the pixels the division left over. */
export function col_last_w(n: int, w: int, g: int): int { return w - col_x(max(1, n) - 1, n, w, g); }
