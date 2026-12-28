// typo/levitate 0.1.0: letters bob above their own shadows; a higher letter has a fainter shadow further away.
// Contract: levitate_shadow(e) per shadow letter, levitate_add(e) per letter (same order, <= 24), setup, step.

let ls: el[24];
let ly: int[24];
let sh: el[24];
let sx: int[24];
let n = 0;
let ns = 0;
let per = 2400;
let hg = 4;
let ph = 40;
let t = 0;

export function levitate_add(e: el) {
  if (n >= 24) { return; }
  ls[n] = e; ly[n] = e.y;
  n++;
}
export function levitate_shadow(e: el) {
  if (ns >= 24) { return; }
  sh[ns] = e; sx[ns] = e.x;
  ns++;
}

function paint() {
  let a = muldiv(t, 360, per);
  let i = 0;
  while (i < n) {
    let s = sin(fix((a + 360 * 4 - i * ph) % 360));    // -1..1
    let up = 1 + int((s + 1) * hg) / 2;                // 1..hg+1 px above the rest
    ls[i].y = ly[i] - up;
    if (i < ns) {
      sh[i].x = sx[i] + up;
      sh[i].alpha = 230 - muldiv(150, up, hg + 1);
    }
    i++;
  }
}

/** period: ms of one bob; height: px the letters rise; phase: degrees between neighbouring letters. */
export function levitate_setup(period: time, height: int, phase: int) {
  per = clamp(int(period), 1000, 10000);
  hg = clamp(height, 1, 12);
  ph = clamp(phase, 0, 180);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function levitate_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
