// bg/meteor 0.1.0: shooting stars. Now and then a meteor enters at the top right, runs down to the left with a tail of
// eight fading bars, and leaves; up to three at once. Behind them a faint static star field. While no meteor flies,
// nothing in the picture changes, so draw() does not run at all. State moves in 40 ms ticks. Deterministic for a given seed.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXM = 3;
const MAXS = 40;

/** Colour family. */
export enum Tone { ice, gold, green }

let W = 192;
let H = 64;
let tone = 0;
let rate = 2;            // per 1000: chance of a new meteor per tick
let ns = 20;
let acc = 0;
let mx: int[3];          // head, 1/256 px; my < -1000 << 8: free
let my: int[3];
let mdx: int[3];         // 1/256 px per tick (negative: to the left)
let mdy: int[3];
let sx: int[40];
let sy: int[40];

function mt_col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #fff0c0 : (l == 1 ? #d8b060 : (l == 2 ? #907030 : (l == 3 ? #503c18 : #281e0c))); }
  if (t == 2) { return l == 0 ? #e0ffe8 : (l == 1 ? #80d8a0 : (l == 2 ? #409068 : (l == 3 ? #205038 : #102820))); }
  return l == 0 ? #e0ecff : (l == 1 ? #90a8d8 : (l == 2 ? #506890 : (l == 3 ? #283858 : #141c30)));
}

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 ice, 1 gold, 2 green; default 0). freq: 1..10 (default 4, about one
 * meteor every 6 seconds). stars: faint background stars 0..40 (default 20).
 */
export function setup(w: int, h: int, tonev: int, freq: int, stars: int) {
  W = max(32, w);
  H = max(16, h);
  tone = clamp(tonev, 0, 2);
  rate = clamp(freq, 1, 10) * 4;
  ns = clamp(stars, 0, MAXS);
  let i = 0;
  while (i < MAXM) { my[i] = 0 - (2000 << 8); i++; }
  i = 0;
  while (i < ns) { sx[i] = rand(W); sy[i] = rand(H); i++; }
  mx[0] = W * 2 / 3 << 8;
  my[0] = 2 << 8;
  mdx[0] = 0 - 1024;
  mdy[0] = 512;
}

/** Flies every meteor by the 40 ms ticks in dt; one may enter. */
export function step(dt: time) {
  acc += clamp(int(dt), 0, 100);
  if (acc < 40) { return; }
  let k = acc / 40;
  acc -= k * 40;
  let fr = 0 - 1;
  let i = 0;
  while (i < MAXM) {
    if (my[i] < 0 - (1000 << 8)) { fr = i; } else {
      mx[i] += mdx[i] * k;
      my[i] += mdy[i] * k;
      if ((mx[i] >> 8) < -20 || (my[i] >> 8) > H + 4) { my[i] = 0 - (2000 << 8); }
    }
    i++;
  }
  if (fr >= 0 && rand(1000) < rate) {
    mx[fr] = (W / 3 + rand(W * 2 / 3)) << 8;
    my[fr] = (0 - 3) << 8;
    mdx[fr] = 0 - (768 + rand(512));
    mdy[fr] = 256 + rand(384);
  }
}

/** Draws the stars, then every meteor's tail (eight bars, head first) . */
export function paint() {
  let i = 0;
  while (i < ns) { pixel(sx[i], sy[i], mt_col(tone, i % 4 == 0 ? 2 : 3)); i++; }
  i = 0;
  while (i < MAXM) {
    if (my[i] >= 0 - (1000 << 8)) {
      for (k in 0..8) {
        fill((mx[i] - mdx[i] * k / 2) >> 8, (my[i] - mdy[i] * k / 2) >> 8, 2, 1, mt_col(tone, k < 1 ? 0 : (k < 3 ? 1 : (k < 5 ? 2 : (k < 7 ? 3 : 4)))));
      }
    }
    i++;
  }
}
