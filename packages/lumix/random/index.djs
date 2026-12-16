// lumix/random 0.1.0: deterministic randomness on int32 (wrapping multiply, masked shifts), card-safe (.dpv).
// Three tools: rnd_hash (stateless: same (x, sd) -> same number, for per-index choices), 8 independent
// xorshift32 streams (rnd_seed / rnd_int ...), and value noise (smooth 0..65535 over Q8 coordinates).
// Independent of the core rand()/seed(), so a package using it does not shift anybody else's random sequence.

let rs: int[8];

// avalanche of one int32 (two multiply-xorshift rounds), result 0..2^31-1
function mixh(v: int): int {
  let h = v;
  h = ((h >> 16) & 65535) ^ h;
  h = h * 0x45d9f3b;
  h = ((h >> 16) & 65535) ^ h;
  h = h * 0x45d9f3b;
  h = ((h >> 16) & 65535) ^ h;
  return h & 0x7FFFFFFF;
}

/** Stateless hash of (x, sd): 0..2^31-1. rnd_hash(i, 7) % 6 picks the same face for item i every run. */
export function rnd_hash(x: int, sd: int): int {
  let h = sd + 0x2545F491;               // mixh(seed), written out: callers stack on this (32 levels on the board)
  h = ((h >> 16) & 65535) ^ h;
  h = h * 0x45d9f3b;
  h = ((h >> 16) & 65535) ^ h;
  h = h * 0x45d9f3b;
  h = ((h >> 16) & 65535) ^ h;
  h = x * 31337 + (h & 0x7FFFFFFF);      // mixh(x * 31337 + that)
  h = ((h >> 16) & 65535) ^ h;
  h = h * 0x45d9f3b;
  h = ((h >> 16) & 65535) ^ h;
  h = h * 0x45d9f3b;
  h = ((h >> 16) & 65535) ^ h;
  return h & 0x7FFFFFFF;
}

/** Start stream st (0..7) from seed. A stream that was never seeded behaves as seed 0. */
export function rnd_seed(st: int, sd: int) {
  rs[st & 7] = mixh(sd ^ 0x6A09E667) | 1;
}

/** Next number of stream st: 0..2^31-1 (xorshift32). */
export function rnd_next(st: int): int {
  let i = st & 7;
  let x = rs[i];
  if (x == 0) { x = 0x1B873593; }
  x = x ^ (x << 13);
  x = x ^ ((x >> 17) & 0x7FFF);
  x = x ^ (x << 5);
  rs[i] = x;
  return x & 0x7FFFFFFF;
}

/** 0..n-1 from stream st (0 when n <= 0). */
export function rnd_int(st: int, n: int): int {
  if (n <= 0) { return 0; }
  return rnd_next(st) % n;
}

/** a..b inclusive from stream st. */
export function rnd_range(st: int, a: int, b: int): int {
  if (b <= a) { return a; }
  return a + rnd_next(st) % (b - a + 1);
}

/** True pct times in 100 (pct 0..100). */
export function rnd_chance(st: int, pct: int): bool {
  return rnd_next(st) % 100 < pct;
}

// lattice value 0..65535 at integer point (x, y)
function lat(x: int, y: int, sd: int): int {
  return rnd_hash(x + y * 7919, sd) & 65535;
}

// smoothstep of f in 0..256 -> 0..256: 3f^2 - 2f^3
function smooth(f: int): int {
  return (f * f * (768 - 2 * f)) >> 16;
}

/** Value noise along x (Q8: 256 = one cell, so x / 256 cells): smooth 0..65535, same for the same (x, sd). */
export function rnd_noise1(x: int, sd: int): int {
  let c = x >> 8;
  let s = smooth(x & 255);
  let a = lat(c, 0, sd);
  let b = lat(c + 1, 0, sd);
  return a + (((b - a) * s) >> 8);
}

/** Value noise over (x, y), both Q8: smooth 0..65535 (bilinear between lattice values, smoothstep weights). */
export function rnd_noise2(x: int, y: int, sd: int): int {
  let cx = x >> 8;
  let cy = y >> 8;
  let sx = smooth(x & 255);
  let sy = smooth(y & 255);
  let a = lat(cx, cy, sd);
  let b = lat(cx + 1, cy, sd);
  let c = lat(cx, cy + 1, sd);
  let d = lat(cx + 1, cy + 1, sd);
  let top = a + (((b - a) * sx) >> 8);
  let bot = c + (((d - c) * sx) >> 8);
  return top + (((bot - top) * sy) >> 8);
}
