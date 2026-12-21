// typo/bar-drop-light 0.1.0: bars fall one by one from above onto their rest position, bounce once and settle.
// Each landing flashes the word paired with that bar white, then returns it to its own colour and leaves it lit.
// Before its bar lands a word is dim; after the cycle period everything resets. Up to 8 pairs, integer math only.
// Contract: bardroplight_add(bar, word) per pair in reading order, bardroplight_setup(...) once from init(),
// bardroplight_step(dt) from update(). The bar is an empty <div> with a background; the word is a <text>.

const MAXP = 8;

let bars: el[8];
let words: el[8];
let by: int[8];          // rest y of each bar
let wc: color[8];        // rest colour of each word
let n = 0;
let t = 0;
let start = 400;
let stag = 450;
let fall = 280;
let settle = 220;
let hop = 5;
let drop = 40;
let flash = 120;
let per = 30000;

export function bardroplight_add(bar: el, word: el) {
  if (n >= MAXP) { return; }
  bars[n] = bar;
  words[n] = word;
  by[n] = bar.y;
  wc[n] = word.color;
  n++;
}

function paint() {
  let i = 0;
  while (i < n) {
    let s = t - start - i * stag;       // ms since this bar was released
    if (s < 0) {
      bars[i].y = by[i] - drop;
      bars[i].alpha = 0;
      words[i].alpha = 70;
      words[i].color = wc[i];
    } else if (s < fall) {
      let u = s * 256 / fall;           // 0..256, gravity: offset ~ (1-u^2)
      bars[i].y = by[i] - drop + drop * (u * u >> 8) / 256;
      bars[i].alpha = 255;
    } else {
      let r = s - fall;
      bars[i].alpha = 255;
      if (r < settle) {
        let q = r * 256 / settle;       // parabola 0..256..0
        bars[i].y = by[i] - hop * (q * (256 - q) >> 6) / 256;
      } else {
        bars[i].y = by[i];
      }
      words[i].alpha = 255;
      words[i].color = r < flash ? #ffffff : wc[i];
    }
    i++;
  }
}

/**
 * start: ms before the first bar is released (0..20000); stagger: ms between bars (0..2000);
 * fallms: ms of one fall (80..2000); settlems: ms of the bounce (0..1000); hoppx: bounce height (0..12);
 * dropd: px each bar falls from (8..120); flashms: white flash (0..500); period: cycle ms (1000..60000).
 */
export function bardroplight_setup(startms: int, stagger: int, fallms: int, settlems: int, hoppx: int, dropd: int, flashms: int, period: int) {
  start = clamp(startms, 0, 20000);
  stag = clamp(stagger, 0, 2000);
  fall = clamp(fallms, 80, 2000);
  settle = clamp(settlems, 1, 1000);
  hop = clamp(hoppx, 0, 12);
  drop = clamp(dropd, 8, 120);
  flash = clamp(flashms, 0, 500);
  per = clamp(period, 1000, 60000);
  t = 0;
  paint();
}

/** Advances by dt (ms) and moves the bars and words. Call from update(). */
export function bardroplight_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % per;
  paint();
}
