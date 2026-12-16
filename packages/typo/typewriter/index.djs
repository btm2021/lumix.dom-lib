// typo/typewriter 1.0.0: reveals a text element character by character, with an optional blinking caret.
// Technique: the text is not rewritten (there is no substring in the language); its clip box grows by one
// character cell every `ms`, so the element must be LEFT-ALIGNED and its glyph advance known (6 px for the
// built-in 5x7 font). The caret is any small text element (e.g. "_") moved to the end of what is shown.
// Up to 4 typewriters at once (slots). Call typewriter_step(dt) from update().

const MAXS = 4;

let es: el[4];
let cs: el[4];           // caret per slot (none: no caret)
let nch: int[4];         // characters to reveal
let cw: int[4];          // advance per character, px
let per: int[4];         // ms per character
let tt: int[4];          // ms since start
let shown: int[4];
let cx: int[4];          // caret x when nothing is shown
let used = 0;
let blink = 0;           // ms, caret blink clock

/**
 * Starts revealing element e (left-aligned text): chars characters, cwid px each (6 for the built-in font),
 * one every ms. Hides it fully first. Returns the slot (0..3) to use with the other functions; -1 when all
 * four slots are taken.
 */
export function typewriter_start(e: el, chars: int, cwid: int, ms: time): int {
  if (used >= MAXS) { return -1; }
  let s = used;
  used++;
  es[s] = e;
  cs[s] = none;
  nch[s] = max(1, chars);
  cw[s] = max(1, cwid);
  per[s] = max(10, int(ms));
  tt[s] = 0;
  shown[s] = 0;
  e.clip_x = 0;
  e.clip_y = 0;
  e.clip_h = e.h;
  e.clip_w = 0;
  return s;
}

/** Gives slot s a caret element c (e.g. a text "_"): it follows the last shown character and blinks (500 ms). */
export function typewriter_caret(s: int, c: el) {
  if (s < 0 || s >= used) { return; }
  cs[s] = c;
  cx[s] = es[s].x;
  c.x = cx[s];
}

/** Starts slot s again from an empty text. */
export function typewriter_restart(s: int) {
  if (s < 0 || s >= used) { return; }
  tt[s] = 0;
  shown[s] = 0;
  es[s].clip_w = 0;
  if (cs[s] != none) { cs[s].x = cx[s]; }
}

/** True when every character of slot s is shown. */
export function typewriter_done(s: int): bool {
  if (s < 0 || s >= used) { return true; }
  return shown[s] >= nch[s];
}

/** Advances every slot by dt (ms): grows the clip box, moves and blinks the carets. Call from update(). */
export function typewriter_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  blink = (blink + d) % 1000;
  let s = 0;
  while (s < used) {
    if (shown[s] < nch[s]) {
      tt[s] += d;
      let k = min(nch[s], tt[s] / per[s]);
      if (k != shown[s]) {
        shown[s] = k;
        es[s].clip_w = k * cw[s];
        if (cs[s] != none) { cs[s].x = cx[s] + k * cw[s]; }
      }
    }
    if (cs[s] != none) { cs[s].visible = shown[s] < nch[s] || blink < 500; }
    s++;
  }
}
