// typo/blinds 0.1.0: K copies of a word, copy k shows slat k (live clip window); slats open from a thin line, one after
// the other, hold, turn shut. Contract: blinds_add(e) per slat top to bottom (3..8), blinds_setup(...), blinds_step(dt).

let es: el[8];
let n = 0;
let hh = 1;
let t = 0;
let per = 5600;
let tn = 600;
let sg = 90;

export function blinds_add(e: el) {
  if (n >= 8) { return; }
  es[n] = e;
  hh = e.h;
  n++;
}

function smooth(u: int): int {
  let v = clamp(u, 0, 1000);
  return muldiv(muldiv(v, v, 1000), 3000 - 2 * v, 1000);
}

function paint() {
  if (n == 0) { return; }
  let i = 0;
  while (i < n) {
    let s0 = muldiv(hh, i, n);
    let s1 = muldiv(hh, i + 1, n);
    let sh = s1 - s0;
    let a = t - i * sg;                      // opening
    let b = t - (per - tn - (n - 1) * sg - 250) - i * sg;   // closing
    let g = smooth(muldiv(a, 1000, tn));
    if (b > 0) { g = 1000 - smooth(muldiv(b, 1000, tn)); }
    let o = muldiv(sh, g, 1000);
    es[i].clip_y = s0 + (sh - o) / 2;
    es[i].clip_h = o;
    i++;
  }
}

/** period: ms of one cycle; turn: ms a slat takes to open / close; stagger: ms between slats. */
export function blinds_setup(period: time, turn: time, stagger: time) {
  per = clamp(int(period), 3000, 16000);
  tn = clamp(int(turn), 200, 3000);
  sg = clamp(int(stagger), 0, 500);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function blinds_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
