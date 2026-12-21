// typo/diagonal-wipe 0.1.0: a slanted front builds letters bottom-up in steps (clip_y), white hot edge, then erases top-down.
// Contract: diagonalwipe_add(e) per letter (<= 32), diagonalwipe_setup(...) in init(), diagonalwipe_step(dt) in update().

let es: el[32];
let cx: int[32];
let hh: int[32];
let n = 0;
let x0 = 0;
let x1 = 1;
let t = 0;
let per = 5000;
let sl = 3;
let st = 3;
let base: color = #30d0ff;

export function diagonalwipe_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  cx[n] = e.x + e.w / 2;
  hh[n] = e.h;
  if (n == 0 || e.x < x0) { x0 = e.x; }
  if (n == 0 || e.x + e.w > x1) { x1 = e.x + e.w; }
  n++;
}

// fraction 0..1000 of letter i built when the front is at f (px, the front's bottom end)
function built(i: int, f: int): int {
  let band = max(8, (x1 - x0) * sl / max(1, n));   // px over which a letter grows
  return clamp(muldiv(f - cx[i], 1000, band), 0, 1000);
}

function paint() {
  let span = (x1 - x0) * (sl + max(1, n)) / max(1, n) + 16;
  let tin = per * 36 / 100;
  let tout = per * 30 / 100;
  let hold = per - tin - tout - per / 10;
  let i = 0;
  while (i < n) {
    let h = hh[i];
    let cy = h;                 // clip_y: h = nothing shown, 0 = whole letter
    let hot = 0;
    if (t < tin) {
      let f = x0 - 8 + muldiv(span, t, tin);
      let b = built(i, f);
      cy = h - (muldiv(h, b, 1000) / st) * st;
      if (b > 0 && b < 1000) { hot = 255 - b / 5; } else if (b >= 1000) { hot = max(0, 55 - muldiv(f - cx[i], 4, 1)); }
    } else if (t < tin + hold) {
      cy = 0;
    } else if (t < tin + hold + tout) {
      let f = x0 - 8 + muldiv(span, t - tin - hold, tout);
      let b = built(i, f);
      cy = (muldiv(h, b, 1000) / st) * st;
      if (b >= 1000) { cy = h; }
    }
    es[i].clip_y = cy;
    es[i].color = mix(base, #ffffff, fix(clamp(hot, 0, 255)) / 255);
    i++;
  }
}

/** base: letter colour; period: ms of one cycle; slope: how many letters the slanted front spans; step: px per stair. */
export function diagonalwipe_setup(basec: color, period: time, slope: int, step: int) {
  base = basec;
  per = clamp(int(period), 2500, 16000);
  sl = clamp(slope, 1, 8);
  st = clamp(step, 1, 8);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function diagonalwipe_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
