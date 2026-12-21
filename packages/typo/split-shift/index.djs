// typo/split-shift 0.1.0: two copies of a word, one shows the top part, one the bottom part (live clip window);
// they slide in from opposite sides, lock, jolt apart twice, slide out.
// Contract: splitshift_add(top), splitshift_add(bottom), splitshift_setup(...) in init(), splitshift_step(dt) in update().

let es: el[2];
let n = 0;
let tx = 0;
let bx = 0;
let hh = 1;
let ww = 1;
let t = 0;
let per = 5600;
let cutp = 50;
let jl = 4;

export function splitshift_add(e: el) {
  if (n == 0) { es[0] = e; tx = e.x; hh = e.h; ww = e.w; }
  else if (n == 1) { es[1] = e; bx = e.x; }
  n++;
}

function ease(u: int): int {          // 0..1000 -> 0..1000, ease out cubic
  let q = 1000 - clamp(u, 0, 1000);
  return 1000 - muldiv(muldiv(q, q, 1000), q, 1000);
}

function paint() {
  if (n < 2) { return; }
  let tin = 700;
  let tout = 600;
  let off = 0;                          // + = top to the right, bottom to the left
  if (t < tin) { off = muldiv(ww, 1000 - ease(muldiv(t, 1000, tin)), 1000); }
  else if (t > per - tout) { let u = muldiv(t - (per - tout), 1000, tout); off = 0 - muldiv(ww, muldiv(u, u, 1000), 1000); }
  else {
    let j = t - per * 45 / 100;         // two jolts near the middle of the hold
    if (j >= 0 && j < 140) { off = jl; } else if (j >= 260 && j < 360) { off = 0 - jl / 2; }
  }
  let c = hh * cutp / 100;
  es[0].x = tx + off;
  es[0].clip_h = c;
  es[1].x = bx - off;
  es[1].clip_y = c;
}

/** period: ms of one cycle; cut: where the halves part, % of the box height; jolt: px the halves slip apart. */
export function splitshift_setup(period: time, cut: int, jolt: int) {
  per = clamp(int(period), 3000, 16000);
  cutp = clamp(cut, 20, 80);
  jl = clamp(jolt, 0, 12);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function splitshift_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
