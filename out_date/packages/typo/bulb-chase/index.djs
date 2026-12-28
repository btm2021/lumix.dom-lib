// typo/bulb-chase 0.1.0: letters drawn as lamps (fill="dots(Npx, ...)"), the lamp colours chase one bulb per tick,
// rest in one colour, chase back. Contract: bulbchase_add(e) (<= 32), bulbchase_setup(cell, cycle, tick, run), bulbchase_step(dt).

let es: el[32];
let n = 0;
let cl = 3;
let cy = 3;
let tk = 120;
let rn = 3000;
let t = 0;
let pos = 0;
let dir = 1;

export function bulbchase_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let i = 0;
  while (i < n) {
    es[i].fill_x = pos * cl;
    i++;
  }
}

/** cell: lamp pitch of the dots fill (px); cycle: colours in it; tick: ms per step; run: ms of chasing before a rest. */
export function bulbchase_setup(cell: int, cycle: int, tick: time, run: time) {
  cl = clamp(cell, 2, 16);
  cy = clamp(cycle, 1, 16);
  tk = clamp(int(tick), 40, 1000);
  rn = clamp(int(run), 500, 20000);
  t = 0;
  pos = 0;
  dir = 1;
  paint();
}

/** Advances by dt. Call from update(). */
export function bulbchase_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let before = t / tk;
  t += d;
  if (t >= rn + 900) { t = 0; dir = 0 - dir; before = 0; pos = 0; paint(); return; }
  if (t >= rn) { return; }                       // rest: all lamps hold their colour
  if (t / tk != before) {
    pos = (pos + dir + cy) % cy;
    paint();
  }
}
