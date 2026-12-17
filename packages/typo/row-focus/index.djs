// typo/row-focus 0.1.0: A moving tab highlights matched item and price columns, preserving their alignment.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let base: color = #89a2bd;
let accent: color = #ffda77;
let period: int = 2900;

export function rowfocus_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  if (n < 5) { return; }
  let rows = (n - 1) / 2;
  let row = t / period;
  let nxt = (row + 1) % rows;
  let k = clamp((t % period) * 320 / period - 256, 0, 64);
  let i = 0;
  while (i < n) {
    if (i == n - 1) {
      letters[i].y = by[i] + by[row * 2] - by[0] + (by[nxt * 2] - by[row * 2]) * k / 64;
    } else {
      let weight = i / 2 == row ? 64 - k : (i / 2 == nxt ? k : 0);
      letters[i].color = mix(base, accent, fix(weight) / 64);
    }
    i++;
  }
}

export function rowfocus_setup(baseIn: color, accentIn: color, periodIn: time) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 2300, 8000);
  t = 0;

  paint();
}

export function rowfocus_step(dt: time) {
  if (n < 5) { return; }
  t = (t + clamp(int(dt), 0, 100)) % (period * clamp((n - 1) / 2, 1, 11));
  paint();
}
