// border/rainbow 2.0.0: a colour wheel running around the edge of the canvas (rainbow, or a gradient of one colour
// family). Each edge is cut into pieces of `seg` px; a piece's colour is entry (offset + its perimeter position) of a
// 24-colour wheel. Draws ONLY the frame pixels; a canvas is opaque (black inside): put it under the content.
// 2.0.0: runs on the card (script VM): the wheel is a table of constant colours (the card canvas draws constant
// colours only), so "bright" became the choice of wheel (rainbow, gold, ice, fire); draw() runs only when the wheel
// turns by one entry (24 times per period).
// Contract: setup(w, h, ...) from init(), step(dt) from update(), paint() from draw().
import { ring_len } from "border/ring";

/** Colour wheels. */
export enum Wheel { rainbow, gold, ice, fire }

let W = 192;
let H = 64;
let t = 2;
let seg = 16;
let P = 512;
let WL = 0;
let hue = 0;             // wheel offset, Q8 entries
let o = 0;               // whole entries, read by paint()
let v = 0;               // Q8 entries per ms

// colour k (0..23) of wheel w (Wheel): constants only (card canvas)
function wheel(w: int, k: int): color {
  if (w == 0) { return (k < 12 ? (k < 6 ? (k < 3 ? (k < 1 ? #ff0000 : (k < 2 ? #ff2f00 : #ff5d00)) : (k < 4 ? #ff8c00 : (k < 5 ? #f6b000 : #e6cc00))) : (k < 9 ? (k < 7 ? #d6e700 : (k < 8 ? #c0ff03 : #85ff1b)) : (k < 10 ? #4bff32 : (k < 11 ? #11ff49 : #00eb74)))) : (k < 18 ? (k < 15 ? (k < 13 ? #00d0a8 : (k < 14 ? #00b4db : #0593ff)) : (k < 16 ? #1764ff : (k < 17 ? #2835ff : #3a07ff))) : (k < 21 ? (k < 19 ? #6400f1 : (k < 20 ? #9300e1 : #c100d1)) : (k < 22 ? #e000af : (k < 23 ? #eb0075 : #f5003a))))); }
  if (w == 1) { return (k < 12 ? (k < 6 ? (k < 3 ? (k < 1 ? #3c1e00 : (k < 2 ? #5f3500 : #824b00)) : (k < 4 ? #a56200 : (k < 5 ? #c87800 : #d68c0a))) : (k < 9 ? (k < 7 ? #e4a014 : (k < 8 ? #f1b41e : #ffc828)) : (k < 10 ? #ffd54e : (k < 11 ? #ffe173 : #ffee99)))) : (k < 18 ? (k < 15 ? (k < 13 ? #fffabe : (k < 14 ? #ffee99 : #ffe173)) : (k < 16 ? #ffd54e : (k < 17 ? #ffc828 : #f1b41e))) : (k < 21 ? (k < 19 ? #e4a014 : (k < 20 ? #d68c0a : #c87800)) : (k < 22 ? #a56200 : (k < 23 ? #824b00 : #5f3500))))); }
  if (w == 2) { return (k < 12 ? (k < 6 ? (k < 3 ? (k < 1 ? #001450 : (k < 2 ? #002673 : #003796)) : (k < 4 ? #0049b9 : (k < 5 ? #005adc : #0076e5))) : (k < 9 ? (k < 7 ? #0091ee : (k < 8 ? #00adf6 : #00c8ff)) : (k < 10 ? #37d5ff : (k < 11 ? #6ee1ff : #a5eeff)))) : (k < 18 ? (k < 15 ? (k < 13 ? #dcfaff : (k < 14 ? #a5eeff : #6ee1ff)) : (k < 16 ? #37d5ff : (k < 17 ? #00c8ff : #00adf6))) : (k < 21 ? (k < 19 ? #0091ee : (k < 20 ? #0076e5 : #005adc)) : (k < 22 ? #0049b9 : (k < 23 ? #003796 : #002673))))); }
  return (k < 12 ? (k < 6 ? (k < 3 ? (k < 1 ? #780000 : (k < 2 ? #9a0a00 : #bc1400)) : (k < 4 ? #dd1e00 : (k < 5 ? #ff2800 : #ff4100))) : (k < 9 ? (k < 7 ? #ff5a00 : (k < 8 ? #ff7300 : #ff8c00)) : (k < 10 ? #ffa314 : (k < 11 ? #ffb928 : #ffd03c)))) : (k < 18 ? (k < 15 ? (k < 13 ? #ffe650 : (k < 14 ? #ffd03c : #ffb928)) : (k < 16 ? #ffa314 : (k < 17 ? #ff8c00 : #ff7300))) : (k < 21 ? (k < 19 ? #ff5a00 : (k < 20 ? #ff4100 : #ff2800)) : (k < 22 ? #dd1e00 : (k < 23 ? #bc1400 : #9a0a00)))));
}

/**
 * Starts the border. Call once from init().
 * w, h: canvas size in px (cv.w, cv.h). thick: 1..4 px (default 2). segv: piece length 4..64 px (default 16;
 * smaller is smoother and costs more). period: ms for the colours to go once around, 500..60000 (default 3000).
 * wheelv: Wheel (0 rainbow, 1 gold, 2 ice, 3 fire; default 0).
 */
export function setup(w: int, h: int, thick: int, segv: int, period: int, wheelv: int) {
  W = max(2, w);
  H = max(2, h);
  t = clamp(thick, 1, 4);
  seg = clamp(segv, 4, 64);
  P = ring_len(W, H);
  WL = clamp(wheelv, 0, 3);
  v = 24 * 256 / clamp(period, 500, 60000);
}

/** Turns the colours by dt (ms). */
export function step(dt: time) {
  hue = (hue + v * clamp(int(dt), 0, 100)) % (24 << 8);
  o = hue >> 8;
}

/** Draws every piece of the four edges in its colour. Only frame pixels are written. */
export function paint() {
  let k = 24 * 256 / P;                              // wheel entries per perimeter px, Q8
  let x = 0;
  while (x < W) {                                    // top, p = x
    fill(x, 0, min(seg, W - x), t, wheel(WL, (24 * 64 - o + (x * k >> 8)) % 24));
    x += seg;
  }
  let y = 0;
  while (y < H) {                                    // right, p = W + y
    fill(W - t, y, t, min(seg, H - y), wheel(WL, (24 * 64 - o + ((W + y) * k >> 8)) % 24));
    y += seg;
  }
  x = 0;
  while (x < W) {                                    // bottom, p = W + H + x (right to left)
    let n = min(seg, W - x);
    fill(W - x - n, H - t, n, t, wheel(WL, (24 * 64 - o + ((W + H + x) * k >> 8)) % 24));
    x += seg;
  }
  y = 0;
  while (y < H) {                                    // left, p = 2W + H + y (bottom to top)
    let n = min(seg, H - y);
    fill(0, H - y - n, t, n, wheel(WL, (24 * 64 - o + ((2 * W + H + y) * k >> 8)) % 24));
    y += seg;
  }
}
