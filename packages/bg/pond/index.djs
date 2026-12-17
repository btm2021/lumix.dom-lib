// bg/pond 0.1.0: soft rain on a pond. A drop lands at a random place and sends out two wide rounded rings (2:1) that spread
// one pixel a tick and fade through four brightness levels. Up to six drops at once. State moves in 80 ms ticks, so
// draw() runs at most 12 times a second. Deterministic for a given seed.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXN = 6;
const LIFE = 14;         // ticks a ring lives

/** Colour family. */
export enum Tone { aqua, violet, green }

let W = 192;
let H = 64;
let tone = 0;
let rate = 9;            // % chance of a new drop per tick
let acc = 0;
let rx: int[6];
let ry: int[6];
let age: int[6];         // ticks since the drop; >= LIFE: fr

function pd_water(t: int): color { return t == 1 ? #0a0618 : (t == 2 ? #02140c : #02101c); }
function pd_ring(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #20104c : (l == 1 ? #402080 : (l == 2 ? #7040c0 : #b090ff)); }
  if (t == 2) { return l == 0 ? #0c3820 : (l == 1 ? #187040 : (l == 2 ? #30b068 : #80f0a8)); }
  return l == 0 ? #0c4058 : (l == 1 ? #1a7090 : (l == 2 ? #40b0d0 : #a0e8f8));
}

// rounded rectangle outline 2r x r around (x, y)
function ring(x: int, y: int, r: int, c: color) {
  fill(x - 2 * r + 1, y - r, 4 * r - 1, 1, c);
  fill(x - 2 * r + 1, y + r, 4 * r - 1, 1, c);
  fill(x - 2 * r, y - r + 1, 1, 2 * r - 1, c);
  fill(x + 2 * r, y - r + 1, 1, 2 * r - 1, c);
}

/** w, h: canvas size (cv.w, cv.h). tonev: Tone (0 aqua, 1 violet, 2 green; default 0). rain: 1..10 (default 3, about one drop a second). */
export function setup(w: int, h: int, tonev: int, rain: int) {
  W = max(16, w);
  H = max(16, h);
  tone = clamp(tonev, 0, 2);
  rate = clamp(rain, 1, 10) * 3;
  let i = 0;
  while (i < MAXN) { age[i] = LIFE; i++; }
  age[0] = 4;
  rx[0] = W / 2;
  ry[0] = H / 2;
}

/** Ages the rings by the 80 ms ticks in dt and may let a drop fall. */
export function step(dt: time) {
  acc += clamp(int(dt), 0, 100);
  if (acc < 80) { return; }
  let k = acc / 80;
  acc -= k * 80;
  let fr = 0 - 1;
  let i = 0;
  while (i < MAXN) {
    if (age[i] < LIFE) { age[i] += k; } else { fr = i; }
    i++;
  }
  if (fr >= 0 && rand(100) < rate) {
    rx[fr] = rand(W);
    ry[fr] = rand(H);
    age[fr] = 0;
  }
}

/** Fills the water, then draws the two rings of every live drop. */
export function paint() {
  fill(0, 0, W, H, pd_water(tone));
  let i = 0;
  while (i < MAXN) {
    let a = age[i];
    if (a < LIFE) {
      let l = a < 4 ? 3 : (a < 8 ? 2 : (a < 11 ? 1 : 0));
      ring(rx[i], ry[i], a + 1, pd_ring(tone, l));
      if (a >= 3) { ring(rx[i], ry[i], a - 3, pd_ring(tone, l > 0 ? l - 1 : 0)); }
    }
    i++;
  }
}
