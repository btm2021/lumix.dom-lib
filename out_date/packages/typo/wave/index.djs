// typo/wave 1.0.0: letters bobbing up and down in a travelling sine wave. Technique: each letter is its own text
// element (the scene writes one <text> per character; text-split spans cannot be reached from a script today);
// the module keeps their rest y and writes y = rest + sin(phase - i * spread) * amp every frame.
// Up to 32 letters. Call wave_step(dt) from update().

const MAXL = 32;

let es: el[32];
let by: int[32];         // rest y
let n = 0;
let amp = 2;
let spread: fix = 40.0;  // degrees between neighbours
let rate: fix = 0.36;    // degrees per ms
let ph: fix = 0.0;
let running = true;

/** Adds letter element e (in reading order); its current y is its rest position. Up to 32. */
export function wave_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  by[n] = e.y;
  n++;
}

/**
 * Sets the wave: a = amplitude in px 1..8 (default 2), period = ms for one bob 200..10000 (default 1000),
 * spreadv = degrees of phase between two letters 0..180 (default 40; 0 = all letters together).
 */
export function wave_setup(a: int, period: int, spreadv: int) {
  amp = clamp(a, 1, 8);
  rate = fix(360) / clamp(period, 200, 10000);
  spread = fix(clamp(spreadv, 0, 180));
}

/** Stops the wave (letters back at rest) or starts it again. */
export function wave_pause(p: bool) {
  running = !p;
  if (p) {
    let i = 0;
    while (i < n) { es[i].y = by[i]; i++; }
  }
}

/** Advances the wave by dt (ms) and moves every letter. Cost: ~20 steps per letter. Call from update(). */
export function wave_step(dt: time) {
  if (!running) { return; }
  ph += rate * clamp(int(dt), 0, 100);
  if (ph >= 360.0) { ph -= 360.0; }
  let i = 0;
  while (i < n) {
    es[i].y = by[i] + int(sin(ph - spread * i) * amp);
    i++;
  }
}
