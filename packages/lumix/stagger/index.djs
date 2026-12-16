// lumix/stagger 0.1.0: when item i of n starts, GSAP "stagger" style. Pure functions, nothing kept between calls.
// Use with lumix/tween (tw_delay(tw_new(...), stg_delay(i, n, 60ms, From.center, 0))) or lumix/timeline (tl_at).
import { ease_code, Ease } from "lumix/ease";
import { rnd_hash } from "lumix/random";

/** Where the wave starts. center: the middle first, then outwards (a pair shares a step); edges: both ends first;
 *  random: a fixed shuffle chosen by seed (every rank used once). */
export enum From { start, end, center, edges, random }

// a k + c mod n, a a prime above any n we take (so gcd(a, n) = 1): a shuffle of 0..n-1 chosen by seed. n up to 7900.
function prime(j: int): int {
  if (j == 0) { return 7919; }
  if (j == 1) { return 7927; }
  if (j == 2) { return 7933; }
  return 7937;
}
function shuffle(k: int, n: int, sd: int): int {
  let a = prime(rnd_hash(1, sd) & 3);
  let c = rnd_hash(2, sd) % n;
  return (a * k + c) % n;
}

/** Step of item i among n in order f (0 goes first). sd (seed) only matters for From.random; n up to 7900. */
export function stg_rank(i: int, n: int, f: From, sd: int): int {
  if (n <= 1) { return 0; }
  let k = clamp(i, 0, n - 1);
  if (f == From.start) { return k; }
  if (f == From.end) { return n - 1 - k; }
  let d = abs(2 * k - (n - 1)) / 2;       // steps from the middle
  if (f == From.center) { return d; }
  if (f == From.edges) { return (n - 1) / 2 - d; }
  let j = rnd_hash(1, sd) & 3;            // random: shuffle() written out, calls kept at the top (32 levels on the board)
  let a = prime(j);
  let c = rnd_hash(2, sd) % n;
  return (a * k + c) % n;
}

/** Delay of item i of n: each * rank. */
export function stg_delay(i: int, n: int, each: time, f: From, sd: int): time {
  let r = stg_rank(i, n, f, sd);
  return each * r;
}

/** Delay of cell (col, row) in a cols x rows grid, by city-block distance: start = top-left first, end =
 *  bottom-right first, center = middle first, edges = corners first, random = a seeded shuffle of all cells. */
export function stg_grid(col: int, row: int, cols: int, rows: int, each: time, f: From, sd: int): time {
  let c = clamp(col, 0, max(0, cols - 1));
  let r = clamp(row, 0, max(0, rows - 1));
  if (f == From.random) { return each * shuffle(r * cols + c, max(1, cols * rows), sd); }
  if (f == From.start) { return each * (c + r); }
  if (f == From.end) { return each * (cols - 1 - c + rows - 1 - r); }
  let d = (abs(2 * c - (cols - 1)) + abs(2 * r - (rows - 1))) / 2;
  if (f == From.center) { return each * d; }
  return each * ((cols - 1 + rows - 1) / 2 - d);
}

/** Delays spread over total along curve k: item 0 at 0, item n-1 at total (out_* curves bunch the late ones). */
export function stg_ease(i: int, n: int, total: time, k: Ease): time {
  if (n <= 1) { return 0ms; }
  let e = ease_code(int(k), muldiv(clamp(i, 0, n - 1), 65536, n - 1));
  return 1ms * muldiv(int(total), e, 65536);
}
