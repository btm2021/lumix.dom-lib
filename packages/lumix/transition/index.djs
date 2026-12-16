// lumix/transition 0.1.0: in-scene transitions on the card: wipe (4 directions), fade, curtain, box iris, blinds,
// dissolve, pixel mosaic, flip (squash), push. A transition covers the area (first half), fires tr_mid() once when it
// is fully covered (swap the content there), then uncovers it (second half). Push is one half: the old content leaves
// while the new one comes in.
//
// Why numbers and not elements: on the card (script VM, .dpv) a library cannot take element handles, a canvas is
// opaque and cannot be hidden by a script, and only a rect (div with a background) or an uncropped img can be moved
// by a script (x, y, alpha; not w, h). So the scene owns the cover elements (rects in the cover colour) and writes,
// from update(), what this module computes:
//   F covers: up to 4 rects of the whole area (w x h)          f.x = tr_x(s); f.y = tr_y(s); f.alpha = tr_a(s);
//   strips:   rows rects of w x (h / rows), at y = r * h / rows  s.x = tr_strip_x(r);   (blinds)
//   cells:    cols x rows rects of (w / cols) x (h / rows)       c.alpha = tr_cell_a(i); (dissolve, pixels; i = row * cols + col)
//   push:     the content rects / imgs themselves                 old.x = x0 + tr_push(0); new.x = x0 + tr_push(1);
// Text elements cannot be moved on the card: swap texts with alpha at tr_mid(), or push rect / img content only.
// Unused covers get alpha 0. A "real" flip (content squashed, then the back side) needs the compiler to bake frames of
// static content (not available to a library); flip here closes and opens two covers vertically.
// Timing: smoothstep ease on each half (local; moves to lumix/ease when that package exists).
// Cost on the card: a few steps per frame (numbers only); the cover elements are drawn by the display processor.

// Transition kinds (int constants: tr_start() takes an int, so a scene can also step through them)
export const TR_FADE = 0;
export const TR_WIPE_LEFT = 1;
export const TR_WIPE_RIGHT = 2;
export const TR_WIPE_UP = 3;
export const TR_WIPE_DOWN = 4;
export const TR_CURTAIN = 5;
export const TR_IRIS = 6;
export const TR_BLINDS = 7;
export const TR_DISSOLVE = 8;
export const TR_PIXELS = 9;
export const TR_FLIP = 10;
export const TR_PUSH_LEFT = 11;
export const TR_PUSH_RIGHT = 12;

let W = 192;
let H = 64;
let cols = 8;
let rows = 4;
let N = 32;
let K = 0;
let dur = 400;           // ms per half
let t = 0;               // ms since tr_start
let busy = false;
let mid = false;         // true during the one tr_step() that reached full cover
let ph = 1;              // 0 covering, 1 uncovering (1 + e = 256 at rest: nothing covered)
let e = 256;             // eased progress of the half, 0..256

// smoothstep on 0..256
function ease(q: int): int {
  return q * q * (768 - 2 * q) >> 16;
}

// how much is covered, 0..256 (covering kinds)
function cov(): int {
  return ph == 0 ? e : 256 - e;
}

// travel of the travelling kinds (wipes): -256 (before) .. 0 (covering all) .. 256 (gone the other way)
function trav(): int {
  return ph == 0 ? e - 256 : e;
}

function is_push(): bool {
  return K == TR_PUSH_LEFT || K == TR_PUSH_RIGHT;
}

/**
 * Area of the transition (w x h px, usually the panel) and the grid of the cell kinds: cols x rows cells
 * (dissolve, pixels; at most 64) and rows strips (blinds). Call once from init().
 */
export function tr_setup(w: int, h: int, c: int, r: int) {
  W = max(1, w);
  H = max(1, h);
  cols = clamp(c, 1, 64);
  rows = clamp(r, 1, 64);
  while (cols * rows > 64) { cols = max(1, cols / 2); }
  N = cols * rows;
}

/** Starts transition kind k (TR_*) with ms per half (50..5000; push: the whole push). A running one is cut short. */
export function tr_start(k: int, ms: time) {
  K = clamp(k, 0, 12);
  dur = clamp(int(ms), 50, 5000);
  t = 0;
  busy = true;
  mid = false;
  ph = 0;
  e = 0;
}

/** Advances the transition by dt (ms). Call from update() before reading tr_mid() and the covers. */
export function tr_step(dt: time) {
  mid = false;
  if (!busy) { return; }
  let before = t;
  t += clamp(int(dt), 0, 1000);
  if (before < dur && t >= dur) { mid = true; }
  let end = is_push() ? dur : 2 * dur;
  if (t >= end) { busy = false; t = end; }
  if (t < dur) { ph = 0; e = ease(t * 256 / dur); }
  else if (is_push()) { ph = 0; e = 256; }
  else { ph = 1; e = ease((t - dur) * 256 / dur); }
}

/** True while a transition runs. */
export function tr_busy(): bool { return busy; }

/** True in the one frame where the area became fully covered (push: where it ended): swap the content now. */
export function tr_mid(): bool { return mid; }

/** x of full cover s (0..3), relative to the area. */
export function tr_x(s: int): int {
  let c = cov();
  if (K == TR_WIPE_LEFT && s == 0) { return 0 - trav() * W / 256; }
  if (K == TR_WIPE_RIGHT && s == 0) { return trav() * W / 256; }
  if (K == TR_CURTAIN) { return s == 0 ? c * W / 512 - W : (s == 1 ? W - c * W / 512 : 0); }
  if (K == TR_IRIS) { return s == 2 ? c * W / 512 - W : (s == 3 ? W - c * W / 512 : 0); }
  return 0;
}

/** y of full cover s (0..3), relative to the area. */
export function tr_y(s: int): int {
  let c = cov();
  if (K == TR_WIPE_UP && s == 0) { return 0 - trav() * H / 256; }
  if (K == TR_WIPE_DOWN && s == 0) { return trav() * H / 256; }
  if (K == TR_IRIS || K == TR_FLIP) { return s == 0 ? c * H / 512 - H : (s == 1 ? H - c * H / 512 : 0); }
  return 0;
}

/** alpha of full cover s (0..3): 0 when the kind does not use it. */
export function tr_a(s: int): int {
  if (K == TR_FADE) { return s == 0 ? cov() * 255 / 256 : 0; }
  if (K >= TR_WIPE_LEFT && K <= TR_WIPE_DOWN) { return s == 0 ? 255 : 0; }
  if (K == TR_CURTAIN || K == TR_FLIP) { return s < 2 ? 255 : 0; }
  if (K == TR_IRIS) { return s < 4 ? 255 : 0; }
  return 0;
}

/** x of blind strip r (0..rows - 1): strips close one after the other, from both sides in turn. */
export function tr_strip_x(r: int): int {
  if (K != TR_BLINDS) { return W; }
  let c = clamp(cov() * 2 - r * 256 / max(1, rows - 1), 0, 256);
  return r % 2 == 0 ? c * W / 256 - W : W - c * W / 256;
}

/** alpha of cell i (row * cols + col): dissolve = cells in a scrambled order; pixels = from the centre out, fading. */
export function tr_cell_a(i: int): int {
  if (i < 0 || i >= N) { return 0; }
  let c = cov();
  if (K == TR_DISSOLVE) {
    let m = N % 37 == 0 ? 41 : 37;
    return (i * m + 11) % N * 256 < c * N ? 255 : 0;
  }
  if (K == TR_PIXELS) {
    let d = abs(2 * (i % cols) - (cols - 1)) + abs(2 * (i / cols) - (rows - 1));
    let D = cols + rows - 2;
    return clamp(c * (D + 4) - d * 256, 0, 255);   // each ring fades in over 1/(D + 4) of the half
  }
  return 0;
}

/** x offset of the content during a push: layer 0 = old content (leaves), 1 = new content (comes in). */
export function tr_push(layer: int): int {
  if (!is_push()) { return layer == 0 ? 0 : W; }
  let o = e * W / 256;
  if (K == TR_PUSH_LEFT) { return layer == 0 ? 0 - o : W - o; }
  return layer == 0 ? o : o - W;
}
