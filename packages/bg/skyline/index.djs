// bg/skyline 0.1.0: a night city. Towers (made once, seeded) as dark silhouettes on a three-band sky; each window of a tower
// is lit on a rotating 16-step pattern of its own (a hash of tower, column and row), so a few windows switch every
// life ms and none look in step; a red beacon blinks on the tallest tower. Every pixel is painted.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXB = 14;

/** Colour family of the sky and windows. */
export enum Tone { navy, dusk, teal }

let W = 192;
let H = 64;
let nb = 0;
let tone = 0;
let lt = 6;              // lit steps out of 16
let life = 1000;
let tm = 0;              // ms, wrapped at a multiple of 16 life
let ep = 0;              // window pattern step
let bk = 0;              // beacon on
let tall = 0;            // tallest tower
let bxs: int[14];
let bws: int[14];
let bhs: int[14];

function sy_col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #100830 : (k == 1 ? #28104c : #582468); }
  if (t == 2) { return k == 0 ? #04141c : (k == 1 ? #0a2c34 : #145048); }
  return k == 0 ? #050818 : (k == 1 ? #0a1030 : #141c48);
}
function tw_col(t: int, bright: bool): color {
  if (t == 1) { return bright ? #ffc0e0 : #e08ac0; }
  if (t == 2) { return bright ? #c0fff0 : #60d0b8; }
  return bright ? #fff0b0 : #f0c050;
}

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 navy, 1 dusk, 2 teal; default 0). lit: share of lit windows in % 10..70
 * (default 40). life: ms between window switches 300..5000 (default 1000).
 */
export function setup(w: int, h: int, tonev: int, lit: int, lifev: int) {
  W = max(32, w);
  H = max(24, h);
  tone = clamp(tonev, 0, 2);
  lt = clamp(lit, 10, 70) * 16 / 100;
  life = clamp(lifev, 300, 5000);
  let x = 0;
  nb = 0;
  tall = 0;
  while (x < W && nb < MAXB) {
    let bw = 12 + rand(4) * 4;
    bxs[nb] = x;
    bws[nb] = min(bw, W - x);
    bhs[nb] = H / 4 + rand(H / 2);
    if (bhs[nb] > bhs[tall]) { tall = nb; }
    x += bw;
    nb++;
  }
}

/** Advances the window pattern and the beacon by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % (life * 16);
  ep = tm / life;
  bk = (tm / 500) & 1;
}

/** Paints the sky, the towers, their lit windows and the beacon. */
export function paint() {
  fill(0, 0, W, H / 3, sy_col(tone, 0));
  fill(0, H / 3, W, H / 3, sy_col(tone, 1));
  fill(0, H * 2 / 3, W, H - H * 2 / 3, sy_col(tone, 2));
  let b = 0;
  while (b < nb) {
    let top = H - bhs[b];
    fill(bxs[b], top, bws[b], bhs[b], #020308);
    let wc = (bws[b] - 3) / 4;
    let wr = (bhs[b] - 4) / 5;
    let r = 0;
    while (r < wr) {
      let c = 0;
      while (c < wc) {
        let hs = (b * 37 + c * 91 + r * 57 + b * c * r) & 15;
        if ((hs + ep) % 16 < lt) { fill(bxs[b] + 2 + c * 4, top + 3 + r * 5, 2, 2, tw_col(tone, (hs & 1) == 1)); }
        c++;
      }
      r++;
    }
    b++;
  }
  if (bk == 1) { pixel(bxs[tall] + bws[tall] / 2, H - bhs[tall] - 1, #ff2020); }
}
