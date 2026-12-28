// lumix/mock 0.1.0: fake live data for Studio previews and tests: gold price, USD rate, temperature, visitors,
// a percentage, each a seeded random walk stepped on a fixed period. Deterministic: same seed, same values, frame
// for frame. Uses its own generator (an LCG), so the scene's rand() sequence is not disturbed.

/** The feeds. gold: VND per chỉ (around 7 700 000, steps of 10 000); usd: VND per USD (around 25 400, steps of 5);
 * temp: °C (18..38); visitors: a counter that only grows; pct: 0..100. */
export enum Feed { gold, usd, temp, visitors, pct }

let s = 1;
let period = 1000;
let tm = 0;
let ticks = 0;
let val: int[5];         // set by mock_setup (no initialiser: see the report on .dpv array initialisers)
let prv: int[5];

/** Next number of the generator, 0..n-1 (n 1..32767). */
export function mock_rand(n: int): int {
  s = s * 1103515245 + 12345;
  return ((s >> 16) & 32767) % clamp(n, 1, 32767);
}

/** Call first (init()). Starts every feed at its base value; sd (seed) picks the walk; periodms (100..60000): time between two steps. */
export function mock_setup(sd: int, periodms: time) {
  s = sd;
  period = clamp(int(periodms), 100, 60000);
  tm = 0;
  ticks = 0;
  val[0] = 7700000; val[1] = 25400; val[2] = 28; val[3] = 0; val[4] = 50;
  let i = 0;
  while (i < 5) { prv[i] = val[i]; i++; }
}

/** One step of every feed now. */
export function mock_tick() {
  let i = 0;
  while (i < 5) { prv[i] = val[i]; i++; }
  val[0] = clamp(val[0] + (mock_rand(5) - 2) * 10000, 6000000, 9500000);
  val[1] = clamp(val[1] + (mock_rand(7) - 3) * 5, 23000, 28000);
  val[2] = clamp(val[2] + mock_rand(3) - 1, 18, 38);
  val[3] = val[3] + mock_rand(6);
  val[4] = clamp(val[4] + mock_rand(7) - 3, 0, 100);
  ticks++;
}

/** Advances the clock by dt (ms); steps the feeds every period. Call from update(). */
export function mock_step(dt: time) {
  tm += clamp(int(dt), 0, 1000);
  if (tm >= period) {
    tm -= period;
    mock_tick();
  }
}

/** Current value of feed f. */
export function mock_val(f: Feed): int { return val[int(f)]; }

/** Value of feed f before the last step (for rise/fall). */
export function mock_prev(f: Feed): int { return prv[int(f)]; }

/** Steps done since mock_setup(). */
export function mock_ticks(): int { return ticks; }
