// border/ring 2.0.0: helper for border/* packages (not an effect by itself). A frame of thickness t inside a w x h
// canvas is walked as one perimeter coordinate p in 0..ring_len(w, h) - 1: top edge left to right (p = x), right
// edge top to bottom (p = w + y), bottom edge right to left, left edge bottom to top. Only frame pixels are written.
// 2.0.0 (runs on the card): the card's canvas draws constant colours only, so colours are a glow (Glow) and a level
// 0..7 from the table below instead of a free colour; ring_xy() places a dot on the ring (border/lights).
// A canvas is opaque (black inside the frame): put the border canvas under the content.

/** Glow colours of the border packages. */
export enum Glow { gold, red, green, blue, white, pink, cyan, orange }

/** Colour of glow g (Glow) at level l (0 = black .. 7 = full): constants only (the card draws constant colours). */
export function glow(g: int, l: int): color {
  if (g == 0) { return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #0b0900) : (l < 3 ? #221a00 : #423100)) : (l < 6 ? (l < 5 ? #684e00 : #957000) : (l < 7 ? #c79600 : #ffc000))); }
  if (g == 1) { return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #0b0100) : (l < 3 ? #220400 : #420800)) : (l < 6 ? (l < 5 ? #680d00 : #951300) : (l < 7 ? #c71900 : #ff2000))); }
  if (g == 2) { return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #010b03) : (l < 3 ? #042209 : #084210)) : (l < 6 ? (l < 5 ? #0d681a : #139525) : (l < 7 ? #19c732 : #20ff40))); }
  if (g == 3) { return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #01040b) : (l < 3 ? #040d22 : #081942)) : (l < 6 ? (l < 5 ? #0d2768 : #133895) : (l < 7 ? #194bc7 : #2060ff))); }
  if (g == 4) { return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #0b0b0b) : (l < 3 ? #222222 : #424242)) : (l < 6 ? (l < 5 ? #686868 : #959595) : (l < 7 ? #c7c7c7 : #ffffff))); }
  if (g == 5) { return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #0b0309) : (l < 3 ? #22091a : #421031)) : (l < 6 ? (l < 5 ? #681a4e : #952570) : (l < 7 ? #c73296 : #ff40c0))); }
  if (g == 6) { return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #000a0b) : (l < 3 ? #001e22 : #003a42)) : (l < 6 ? (l < 5 ? #005b68 : #008395) : (l < 7 ? #00afc7 : #00e0ff))); }
  return (l < 4 ? (l < 2 ? (l < 1 ? #000000 : #0b0500) : (l < 3 ? #220f00 : #421d00)) : (l < 6 ? (l < 5 ? #682e00 : #954100) : (l < 7 ? #c75800 : #ff7000)));
}

/** Length of the perimeter coordinate of a w x h canvas: 2 * (w + h). */
export function ring_len(w: int, h: int): int {
  return 2 * (w + h);
}

/** The whole frame in glow g at level l: four fills. */
export function ring_frame(w: int, h: int, t: int, g: int, l: int) {
  fill(0, 0, w, t, glow(g, l));
  fill(0, h - t, w, t, glow(g, l));
  fill(0, t, t, h - 2 * t, glow(g, l));
  fill(w - t, t, t, h - 2 * t, glow(g, l));
}

// first dash start on an edge that begins at perimeter position s: in -period..0
function first(o: int, s: int, period: int): int {
  let r = (o - s) % period;
  if (r < 0) { r += period; }
  return r - period;
}

/**
 * Dashes of `dash` px every `period` px along the whole frame, the first one starting at perimeter position o
 * (any integer), t px thick, glow g at level l. Dashes are cut at the corners and continue on the next edge.
 */
export function ring_dashes(w: int, h: int, t: int, o: int, dash: int, period: int, g: int, l: int) {
  let s = first(o, 0, period);                       // top: x = q
  while (s < w) {
    let a = max(s, 0);
    let b = min(s + dash, w);
    if (b > a) { fill(a, 0, b - a, t, glow(g, l)); }
    s += period;
  }
  s = first(o, w, period);                           // right: y = q - w
  while (s < h) {
    let a = max(s, 0);
    let b = min(s + dash, h);
    if (b > a) { fill(w - t, a, t, b - a, glow(g, l)); }
    s += period;
  }
  s = first(o, w + h, period);                       // bottom: x = w - 1 - (q - w - h)
  while (s < w) {
    let a = max(s, 0);
    let b = min(s + dash, w);
    if (b > a) { fill(w - b, h - t, b - a, t, glow(g, l)); }
    s += period;
  }
  s = first(o, 2 * w + h, period);                   // left: y = h - 1 - (q - 2w - h)
  while (s < h) {
    let a = max(s, 0);
    let b = min(s + dash, h);
    if (b > a) { fill(0, h - b, t, b - a, glow(g, l)); }
    s += period;
  }
}

/**
 * Top left corner of an s x s dot centred on perimeter position p (wrapped) of a w x h frame, kept inside the canvas:
 * x when y is false, else y.
 */
export function ring_xy(w: int, h: int, s: int, p: int, y: bool): int {
  let P = 2 * (w + h);
  let q = p % P;
  if (q < 0) { q += P; }
  let x = 0;
  let yy = 0;
  if (q < w) { x = q; } else if (q < w + h) { x = w - 1; yy = q - w; }
  else if (q < 2 * w + h) { x = 2 * w + h - 1 - q; yy = h - 1; } else { yy = P - 1 - q; }
  let v = y ? yy : x;
  let m = y ? h : w;
  return clamp(v - s / 2, 0, m - s);
}
