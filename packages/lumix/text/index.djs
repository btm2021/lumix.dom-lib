// lumix/text 0.1.1: text effects for the card. Two kinds:
//  1. Per letter, drawn on a canvas: the scene keeps the string (a library cannot take a string on the card) and
//     draws each letter with text(); this module computes, per letter index, an offset (tx_dx, tx_dy), whether it is
//     shown (tx_on) and its colour (tx_col). Letters come in (drop, rise, slide, fade, bounce, typewriter), loop
//     (wave, jump one at a time, rainbow, breathe, running gradient) and go out (fall, rise, fade, untype).
//  2. Whole element (live data text, {{ }} and feeds): the card can only drive alpha and colour of a text element
//     (no x / y, no rotation, no scale, no font size change), so tx_breathe_a(), tx_hue(), tx_blend() give an alpha or
//     a colour to write into the element; tx_count*() counts a number up or down with an ease and a small landing hop.
// A canvas is opaque and the tree runtime keeps its last picture: start draw() with clear() (cheap on a strip:
// 192 x 12 px = 145 steps). Letters per canvas: the draw loop must have a constant bound (text() layers come from a
// pool sized at compile time), at most 32 here.
//
// Scene draw loop (copy; flat, the board bounds nesting at 32 levels with the calls):
//   clear(#000000);
//   let x = X0;
//   for (i in 0..24) {
//     if (i >= len(s)) { break; }
//     let dy = tx_dy(i);
//     let c = tx_col(i, #ffcc00, #ff4000);
//     if (tx_on(i)) { text(x + tx_dx(i), Y0 + dy, sub(s, i, 1), c); }
//     x += text_width(sub(s, i, 1));
//   }
// Eases are local integer curves (move to lumix/ease when that package exists). Deterministic: no rand().

const MAXL = 32;

// in effects
export const TX_NONE = 0;
export const TX_DROP = 1;     // from above
export const TX_RISE = 2;     // from below
export const TX_SLIDE = 3;    // from the right
export const TX_FADE = 4;     // from black
export const TX_BOUNCE = 5;   // from above, bouncing on landing
export const TX_TYPE = 6;     // typewriter: appear one by one
// loop effects
export const TX_WAVE = 1;     // travelling sine wave
export const TX_JUMP = 2;     // one letter hops at a time
export const TX_RAINBOW = 3;  // hue running across the letters
export const TX_BREATHE = 4;  // whole word brightening and dimming
export const TX_GRADIENT = 5; // gradient c1 -> c2 running across the letters
// out effects
export const TX_FALL = 1;     // fall down
export const TX_UP = 2;       // fly up
export const TX_FADEOUT = 3;  // fade to black
export const TX_UNTYPE = 4;   // disappear from the last letter back

let n = 1;
let fin = 0;             // in effect
let lp = 0;              // loop effect
let fo = 0;              // out effect (0: not going out)
let stag = 60;           // ms between two letters
let din = 400;           // ms of one letter's entrance
let dist = 12;           // px travelled by drop / rise / slide / fall
let amp = 2;             // px of wave / jump
let per = 1200;          // ms of one loop cycle
let tm = 0;              // ms since tx_start (stops when nothing moves any more)
let to = 0;              // ms since tx_out
let dout = 300;

// count
let c0 = 0;
let c1 = 0;
let ct = 0;
let cms = 1000;
let cv = 0;

// Functions are kept flat (one operation per line where it nests): the board bounds the nesting of a whole call
// chain at 32 levels, and the scene's draw loop already spends about 10 of them.

// ease out (cubic) and ease in (quadratic) on 0..256
function eout(q: int): int {
  let r = 256 - q;
  let r2 = r * r >> 8;
  return 256 - r2 * r / 256;
}
function ein(q: int): int { return q * q / 256; }

// bounce ease out on 0..256: a fall, then hops of 1/4 and 1/16 of the height
function bounce(q: int): int {
  if (q < 160) { return q * q / 100; }                         // 0..256 at q = 160
  if (q < 224) { let u = q - 192; return 256 - (1024 - u * u) / 16; }   // hop of 64/256
  let u = q - 240; return 256 - (256 - u * u) / 16;            // hop of 16/256
}

// progress 0..256 of letter i's entrance
function qin(i: int): int {
  if (fin == TX_NONE) { return 256; }
  let a = (tm - i * stag) * 256;
  return clamp(a / max(1, din), 0, 256);
}

// progress 0..256 of letter i's exit (0: not leaving)
function qout(i: int): int {
  if (fo == 0) { return 0; }
  let j = fo == TX_UNTYPE ? n - 1 - i : i;
  let a = (to - j * stag) * 256;
  return clamp(a / max(1, dout), 0, 256);
}

/**
 * Starts the effect for a text of nl letters (len(s); 1..32). inv: in effect TX_* (TX_NONE: shown at once).
 * loopv: loop effect TX_WAVE..TX_GRADIENT or 0. stagger: ms between letters (0..1000, default 60).
 * ms: one letter's entrance (50..5000, default 400). Call again for a new text (a data field changed).
 */
export function tx_start(nl: int, inv: int, loopv: int, stagger: time, ms: time) {
  n = clamp(nl, 1, MAXL);
  fin = clamp(inv, 0, 6);
  lp = clamp(loopv, 0, 5);
  stag = clamp(int(stagger), 0, 1000);
  din = clamp(int(ms), 50, 5000);
  fo = 0;
  tm = 0;
  to = 0;
}

/** Distances: d = px of drop / rise / slide / fall (1..64, default 12); a = px of wave / jump (1..16, default 2); period = ms of a loop cycle (200..20000, default 1200). */
export function tx_shape(d: int, a: int, period: time) {
  dist = clamp(d, 1, 64);
  amp = clamp(a, 1, 16);
  per = clamp(int(period), 200, 20000);
}

/** Starts the exit: outv = TX_FALL, TX_UP, TX_FADEOUT or TX_UNTYPE; ms per letter (50..5000). */
export function tx_out(outv: int, ms: time) {
  fo = clamp(outv, 1, 4);
  dout = clamp(int(ms), 50, 5000);
  to = 0;
}

/** True when the exit has finished (every letter gone). */
export function tx_gone(): bool {
  return fo != 0 && to >= (n - 1) * stag + dout;
}

/** Advances the clocks by dt (ms). The letter clock stops once the entrance is over and nothing loops, so draw() stops running. */
export function tx_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  let base = (n - 1) * stag + din;                 // the last letter has landed
  if (tm < base) { tm += d; }
  else if (lp != 0) { tm = base + (tm - base + d) % (per * 64); }
  if (fo != 0 && !tx_gone()) { to += d; }
  if (ct >= cms + 240) { return; }
  ct += d;
  let e = eout(min(256, ct * 256 / max(1, cms)));
  cv = c0 + muldiv(c1 - c0, e, 256);
}

/** Whether letter i is drawn now (typewriter, untype, and letters that have not started yet). */
export function tx_on(i: int): bool {
  if (i >= n) { return false; }
  if (fo == TX_UNTYPE && qout(i) > 0) { return false; }
  if (fin == TX_NONE) { return true; }
  return tm >= i * stag;
}

/** x offset of letter i, px. */
export function tx_dx(i: int): int {
  if (fin != TX_SLIDE) { return 0; }
  let e = eout(qin(i));
  return (256 - e) * dist / 256;
}

// entrance offset (y) at progress q
function in_dy(q: int): int {
  if (fin == TX_DROP) { let e = eout(q); return (e - 256) * dist / 256; }
  if (fin == TX_RISE) { let e = eout(q); return (256 - e) * dist / 256; }
  if (fin == TX_BOUNCE) { let e = bounce(q); return (e - 256) * dist / 256; }
  return 0;
}

// loop offset (y) of letter i; the loop clock starts when the last letter has landed
function loop_dy(i: int): int {
  let lt = tm - (n - 1) * stag - din;
  if (lp == TX_WAVE) {
    let a = fix(lt % per * 360 / per);              // whole degrees: fix(x) * 360 passes int32 from x = 91
    let s = sin(a - fix(i * 40));
    return int(s * amp);
  }
  if (lp != TX_JUMP) { return 0; }
  let hop = per / max(1, n);                         // each letter hops in its slot of the cycle
  let u = lt % per - i * hop;
  if (u < 0 || u >= hop) { return 0; }
  let s = sin(fix(u * 180 / hop));
  return 0 - int(s * amp);
}

/** y offset of letter i, px. */
export function tx_dy(i: int): int {
  let q = qin(i);
  let y = in_dy(q);
  if (q >= 256) { y += loop_dy(i); }
  let qo = qout(i);
  if (fo == TX_FALL) { y += ein(qo) * dist / 256; }
  if (fo == TX_UP) { y -= ein(qo) * dist / 256; }
  return y;
}

// colour of hue h (0..767): red -> green -> blue -> red
function hue(h: int): color {
  let k = h % 768;
  let f = fix(k % 256) / 256;
  if (k < 256) { return mix(#ff0000, #00ff00, f); }
  if (k < 512) { return mix(#00ff00, #0000ff, f); }
  return mix(#0000ff, #ff0000, f);
}

// loop colour of letter i
function loop_col(i: int, ca: color, cb: color): color {
  let lt = max(0, tm - (n - 1) * stag - din);
  let ph = lt % per;
  if (lp == TX_RAINBOW) { return hue(ph * 768 / per + i * 64); }
  if (lp == TX_BREATHE) {
    let s = sin(fix(ph * 360 / per));
    let lo = mix(#000000, ca, 0.25);
    return mix(lo, ca, (1.0 + s) / 2);
  }
  if (lp != TX_GRADIENT) { return ca; }
  let k = (ph * 512 / per + i * 48) % 512;
  let f = fix(k < 256 ? k : 511 - k) / 256;
  return mix(ca, cb, f);
}

/** Colour of letter i: ca is the text colour, cb the second colour of TX_GRADIENT; fades of the in / out effects applied. */
export function tx_col(i: int, ca: color, cb: color): color {
  let c = loop_col(i, ca, cb);
  let lv = fin == TX_FADE ? qin(i) : 256;
  if (fo == TX_FADEOUT) { lv = lv * (256 - qout(i)) / 256; }
  if (lv >= 256) { return c; }
  let f = fix(lv) / 256;
  return mix(#000000, c, f);
}

/** Typewriter cursor: index of the next letter to appear (n when all are out). */
export function tx_cursor(): int {
  if (fin != TX_TYPE) { return n; }
  return clamp(tm / max(1, stag) + 1, 0, n);
}

/** Typewriter cursor blink: true half of every 500 ms. */
export function tx_cursor_on(): bool {
  return tm % 500 < 250;
}

// whole element (live data text): alpha / colour only

/** Breathing alpha (lo..255) on the loop clock: element.alpha = tx_breathe_a(80). */
export function tx_breathe_a(lo: int): int {
  let l = clamp(lo, 0, 255);
  let s = sin(fix(tm % per * 360 / per));
  return l + int((1.0 + s) * (255 - l) / 2);
}

/** Rainbow colour of the whole element on the loop clock: element.color = tx_hue(). */
export function tx_hue(): color {
  return hue(tm % per * 768 / per);
}

/** Colour swinging between ca and cb on the loop clock: element.color = tx_blend(#ffcc00, #ff4000). */
export function tx_blend(ca: color, cb: color): color {
  let k = tm % per * 512 / per;
  let f = fix(k < 256 ? k : 511 - k) / 256;
  return mix(ca, cb, f);
}

/** Counts from a to b in ms (ease out); read the value with tx_count(). */
export function tx_count_start(a: int, b: int, ms: time) {
  c0 = a;
  c1 = b;
  ct = 0;
  cms = clamp(int(ms), 1, 60000);
  cv = a;
}

/** The counted value now. */
export function tx_count(): int { return cv; }

/** True when the count has reached its end. */
export function tx_count_done(): bool { return ct >= cms; }

/** Landing hop of the counted number, px (0 or negative): 240 ms after the count ends. */
export function tx_count_dy(): int {
  if (ct < cms || ct >= cms + 240) { return 0; }
  let s = sin(fix((ct - cms) * 180 / 240));
  return 0 - int(s * 2);
}
