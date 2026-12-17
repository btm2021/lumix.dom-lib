// typo/glitch 0.1.0: rare gentle glitch: one letter jitters and flashes for about 120 ms.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: glitch_add(e) per letter in reading order, glitch_setup(...) once from init(), glitch_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let c0: color = #ffffff;
let gap = 2500;
let amp = 2;
let wait = 2000;
let left = 0;
function restore() {
  let i = 0;
  while (i < n) { es[i].x = bx[i]; es[i].y = by[i]; es[i].color = c0; i++; }
}

function burst() {
  let a = rand(n);
  es[a].x = bx[a] + rand(2 * amp + 1) - amp;
  es[a].y = by[a] + rand(3) - 1;
  es[a].color = rand(2) == 0 ? #00ffff : #ff40ff;
  left = 120;
  wait = gap / 2 + rand(gap);
}

export function glitch_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * base: letter colour (restored after each glitch); gapms: mean ms between glitches 500..20000 (default 2500); a: jitter in px 1..4 (default 2).
 */
export function glitch_setup(base: color, gapms: time, a: int) {
  c0 = base;
  gap = clamp(int(gapms), 500, 20000);
  amp = clamp(a, 1, 4);
  wait = gap;
  left = 0;
}

/** Advances by dt (ms). Call from update(). */
export function glitch_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  if (n == 0) { return; }
  if (left > 0) {
    left -= d;
    if (left <= 0) { restore(); }
    return;
  }
  wait -= d;
  if (wait <= 0) { burst(); }
}
