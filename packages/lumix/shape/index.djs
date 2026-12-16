// lumix/shape 0.1.0: drawing shapes for a canvas: progress bars, rings, discs, pointer arrows, SALE/NEW badges.
// Also the LED palette (Ink, ink()) the other content packages draw with.
// Card rule (.dpv): the colour of fill()/pixel() must be known when the scene compiles, so colours are Ink names,
// never computed colours: ink() returns constants, the card compiler turns each into a palette index.
// Every draw function must be called from draw() (the card rebuilds its drawing layer in draw() only), and the
// card stacks drawing as: fills/pixels, then text. Badges draw text: call them after every fill of the same draw().

/** LED-friendly palette (the colours of lumix/base), plus dim grey for backgrounds of bars. */
export enum Ink { black, white, red, green, blue, yellow, amber, orange, gold, lime, cyan, magenta, pink, gray, dim, navy }

/** Pointing direction of arrow(). */
export enum Dir { up, down, left, right }

/** Badge words: MỚI, NEW, SALE, HOT, and pct: "-N%" (the n argument). */
export enum Badge { moi, neww, sale, hot, pct }

/** The colour of palette entry k (a constant on the card). */
export function ink(k: Ink): color {
  switch (k) {
    case Ink.black: return #000000;
    case Ink.white: return #ffffff;
    case Ink.red: return #ff0000;
    case Ink.green: return #00ff00;
    case Ink.blue: return #0040ff;
    case Ink.yellow: return #ffff00;
    case Ink.amber: return #ffb000;
    case Ink.orange: return #ff6000;
    case Ink.gold: return #ffcc00;
    case Ink.lime: return #80ff00;
    case Ink.cyan: return #00ffff;
    case Ink.magenta: return #ff00ff;
    case Ink.pink: return #ff4080;
    case Ink.gray: return #808080;
    case Ink.dim: return #303030;
    case Ink.navy: return #000050;
  }
  return #000000;
}

/** Rectangle outline, 1 px. */
export function frame(x: int, y: int, w: int, h: int, k: Ink) {
  fill(x, y, w, 1, ink(k));
  fill(x, y + h - 1, w, 1, ink(k));
  fill(x, y + 1, 1, h - 2, ink(k));
  fill(x + w - 1, y + 1, 1, h - 2, ink(k));
}

/** Horizontal progress bar: pct 0..100 of w in fg from the left, the rest in bg. */
export function bar(x: int, y: int, w: int, h: int, pct: int, fg: Ink, bg: Ink) {
  let f = w * clamp(pct, 0, 100) / 100;
  fill(x + f, y, w - f, h, ink(bg));
  fill(x, y, f, h, ink(fg));
}

/** Vertical progress bar: pct 0..100 of h in fg from the bottom, the rest in bg. */
export function vbar(x: int, y: int, w: int, h: int, pct: int, fg: Ink, bg: Ink) {
  let f = h * clamp(pct, 0, 100) / 100;
  fill(x, y, w, h - f, ink(bg));
  fill(x, y + h - f, w, f, ink(fg));
}

/** Filled circle of radius r (0..64) around (cx, cy): one fill per span (midpoint circle). */
export function disc(cx: int, cy: int, r: int, k: Ink) {
  let x = clamp(r, 0, 64);
  let y = 0;
  let e = 1 - x;
  while (x >= y) {
    fill(cx - x, cy - y, 2 * x + 1, 1, ink(k));
    if (y > 0) { fill(cx - x, cy + y, 2 * x + 1, 1, ink(k)); }
    y++;
    if (e < 0) { e += 2 * y + 1; } else {
      if (x >= y) {                        // the rows at +-x are done once, when x leaves them
        fill(cx - y + 1, cy - x, 2 * y - 1, 1, ink(k));
        fill(cx - y + 1, cy + x, 2 * y - 1, 1, ink(k));
      }
      x--;
      e += 2 * (y - x) + 1;
    }
  }
}

/** Circle outline of radius r (0..64) around (cx, cy) (midpoint circle, 8 pixels per step). */
export function ring(cx: int, cy: int, r: int, k: Ink) {
  let x = clamp(r, 0, 64);
  let y = 0;
  let e = 1 - x;
  while (x >= y) {
    pixel(cx + x, cy + y, ink(k)); pixel(cx - x, cy + y, ink(k));
    pixel(cx + x, cy - y, ink(k)); pixel(cx - x, cy - y, ink(k));
    pixel(cx + y, cy + x, ink(k)); pixel(cx - y, cy + x, ink(k));
    pixel(cx + y, cy - x, ink(k)); pixel(cx - y, cy - x, ink(k));
    y++;
    if (e < 0) { e += 2 * y + 1; } else { x--; e += 2 * (y - x) + 1; }
  }
}

/**
 * Round progress: the ring of radius r (1..64) clockwise from 12 o'clock, pct 0..100 of it in fg, the rest in bg
 * (midpoint circle; every point placed by octant, no sin/cos).
 */
export function ring_pct(cx: int, cy: int, r: int, pct: int, fg: Ink, bg: Ink) {
  let x = clamp(r, 1, 64);
  let y = 0;
  let e = 1 - x;
  let m = 0;                               // steps of the midpoint loop = points per octant
  while (x >= y) { m++; y++; if (e < 0) { e += 2 * y + 1; } else { x--; e += 2 * (y - x) + 1; } }
  let on = 8 * m * clamp(pct, 0, 100) / 100;
  x = clamp(r, 1, 64);
  y = 0;
  e = 1 - x;
  let j = 0;
  while (x >= y) {
    pixel(cx + y, cy - x, j < on ? ink(fg) : ink(bg));
    pixel(cx + x, cy - y, 2 * m - 1 - j < on ? ink(fg) : ink(bg));
    pixel(cx + x, cy + y, 2 * m + j < on ? ink(fg) : ink(bg));
    pixel(cx + y, cy + x, 4 * m - 1 - j < on ? ink(fg) : ink(bg));
    pixel(cx - y, cy + x, 4 * m + j < on ? ink(fg) : ink(bg));
    pixel(cx - x, cy + y, 6 * m - 1 - j < on ? ink(fg) : ink(bg));
    pixel(cx - x, cy - y, 6 * m + j < on ? ink(fg) : ink(bg));
    pixel(cx - y, cy - x, 8 * m - 1 - j < on ? ink(fg) : ink(bg));
    j++;
    y++;
    if (e < 0) { e += 2 * y + 1; } else { x--; e += 2 * (y - x) + 1; }
  }
}

/** Solid triangle pointer of size s (1..32): s px long, 2s - 1 px wide, tip at (x, y) pointing d. */
export function arrow(x: int, y: int, s: int, d: Dir, k: Ink) {
  let n = clamp(s, 1, 32);
  let i = 0;
  while (i < n) {
    switch (d) {
      case Dir.up: fill(x - i, y + i, 2 * i + 1, 1, ink(k));
      case Dir.down: fill(x - i, y - i, 2 * i + 1, 1, ink(k));
      case Dir.left: fill(x + i, y - i, 1, 2 * i + 1, ink(k));
      case Dir.right: fill(x - i, y - i, 1, 2 * i + 1, ink(k));
    }
    i++;
  }
}

/** Width in px of badge b (n: the percent of Badge.pct, 1..99): text of the 5x7 font plus 2 px each side. */
export function badge_w(b: Badge, n: int): int {
  switch (b) {
    case Badge.moi: return text_width("MOI") + 5;      // the canvas font has no Ơ: "MOI" + drawn marks (badge_box)
    case Badge.neww: return text_width("NEW") + 4;
    case Badge.sale: return text_width("SALE") + 4;
    case Badge.hot: return text_width("HOT") + 4;
    case Badge.pct: return text_width("-" + str(clamp(n, 1, 99)) + "%") + 4;
  }
  return 0;
}

/**
 * The box of badge b at (x, y), 9 px high, in bg (for MỚI also the horn and acute of the Ơ, in fg: the canvas font has
 * no Vietnamese letters). Several badges in one draw(): every badge_box, then every badge_text.
 */
export function badge_box(x: int, y: int, b: Badge, n: int, bg: Ink, fg: Ink) {
  fill(x, y, badge_w(b, n), 9, ink(bg));
  if (b == Badge.moi) {
    pixel(x + 13, y + 1, ink(fg));      // horn of the O (third letter cell starts at x + 8)
    pixel(x + 11, y, ink(fg));          // acute
  }
}

/** The word of badge b in its box at (x, y), in fg. Text: after every fill of the draw(). */
export function badge_text(x: int, y: int, b: Badge, n: int, fg: Ink) {
  switch (b) {
    case Badge.moi: text(x + 2, y + 1, "MOI", ink(fg));
    case Badge.neww: text(x + 2, y + 1, "NEW", ink(fg));
    case Badge.sale: text(x + 2, y + 1, "SALE", ink(fg));
    case Badge.hot: text(x + 2, y + 1, "HOT", ink(fg));
    case Badge.pct: text(x + 2, y + 1, "-" + str(clamp(n, 1, 99)) + "%", ink(fg));
  }
}

/** One badge (box and word); n = the percent of Badge.pct (ignored by the others). Call it last in draw(). */
export function badge(x: int, y: int, b: Badge, n: int, bg: Ink, fg: Ink) {
  badge_box(x, y, b, n, bg, fg);
  badge_text(x, y, b, n, fg);
}
