// lumix/interact 0.1.0: audience interaction on a sign: a vote (up to 8 options, counts, percent, the leader, bars that
// grow smoothly) and a lucky draw (a reel that spins and lands on the chosen winner with an ease-out, draws without
// repeats from a seed). Input comes from the scene: key(...) of sys/input (kind: interactive), on("command:…") from the
// cloud, or tallies pushed as data. Votes from phones need sys/input pad() (not in flux 1.7.4): README.

let cnt: int[8];       // votes
let shw: int[8];       // shown count * 256 (bars ease towards cnt)
let nopt = 2;
let tot = 0;           // cached by sums(): total, largest count, leader (-1 none or tie)
let mx = 1;
let ld = -1;

// totals after a change (votes come rarely: draw reads the cache)
function sums() {
  tot = 0;
  mx = 1;
  ld = -1;
  let bc = 0;
  let tie = false;
  let i = 0;
  while (i < nopt) {
    let c = cnt[i];
    tot += c;
    mx = max(mx, c);
    if (c > bc) { ld = i; bc = c; tie = false; } else if (c == bc && bc > 0) { tie = true; }
    i++;
  }
  if (tie) { ld = -1; }
}

/** A vote with n options (1..8), all at 0. */
export function iv_setup(n: int) {
  nopt = clamp(n, 1, 8);
  for (i in 0..8) { cnt[i] = 0; shw[i] = 0; }
  sums();
}
/** One vote for option i. */
export function iv_vote(i: int) { if (i >= 0 && i < nopt) { cnt[i] = min(0x3FFFFFFF, cnt[i] + 1); sums(); } }
/** Sets the count of option i (a tally pushed from the cloud). */
export function iv_set(i: int, n: int) { if (i >= 0 && i < nopt) { cnt[i] = max(0, n); sums(); } }
/** Count of option i, all votes, number of options. */
export function iv_count(i: int): int { return i >= 0 && i < nopt ? cnt[i] : 0; }
export function iv_total(): int { return tot; }
export function iv_n(): int { return nopt; }
/** Share of option i in tenths of a percent (0..1000). */
export function iv_pct10(i: int): int {
  return tot == 0 ? 0 : muldiv(iv_count(i), 1000, tot);
}
/** The option with most votes (-1 with no votes or a tie at the top). */
export function iv_lead(): int { return ld; }

/** Eases the shown counts towards the real ones (bars grow in ~0.3 s). Call from update(dt). */
export function iv_tick(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < nopt) {
    let target = cnt[i] * 256;
    let g = (target - shw[i]) * d / 100;
    let v = g == 0 ? target : shw[i] + g;
    if (v != shw[i]) { shw[i] = v; }
    i++;
  }
}

/** Shown (eased) length of option i's bar out of w px, scaled to the largest count. */
export function iv_bar(i: int, w: int): int {
  return i >= 0 && i < nopt ? muldiv(shw[i], w, mx * 256) : 0;
}

/** Horizontal bars, one row of h px per option from y (gap px between), w px long at most; leader in lc, others c.
 *  Call from draw(). */
export function iv_bars(x: int, y: int, w: int, h: int, gap: int, c: color, lc: color) {
  let i = 0;
  while (i < nopt) {
    fill(x, y + i * (h + gap), iv_bar(i, w), h, i == ld ? lc : c);
    i++;
  }
}

// ---------------------------------------------------------------- lucky draw

let rs = 1;            // xorshift32 state
let used0 = 0;         // winners drawn (bits, entries 0..31)
let npk = 0;           // how many
let spn = 10;          // entries on the reel
let p0 = 0;            // reel position at the start, 1/256 entry
let p1 = 0;            // at the end
let pos = 0;           // now
let sdur = 1;
let sms = 0;
let sst = 0;           // 0 idle, 1 spinning, 2 just stopped (one tick), 3 stopped

/** Seed of the draw (the same seed gives the same winners). */
export function sp_seed(s: int) { rs = s == 0 ? 1 : s; used0 = 0; npk = 0; }

/** A winner among n (1..32) entries not drawn before (-1 when all were): xorshift32 from sp_seed. Keep n the same
 *  between two sp_seed calls. */
export function sp_pick(n: int): int {
  let m = clamp(n, 1, 32);
  let free = m - npk;
  if (free <= 0) { return -1; }
  rs = rs ^ (rs << 13);
  rs = rs ^ ((rs >> 17) & 32767);
  rs = rs ^ (rs << 5);
  let k = ((rs & 0x7FFFFFFF) % free) + 1;
  let i = 0;
  while (i < m) {
    if ((used0 & (1 << i)) == 0) { k--; if (k == 0) { used0 = used0 | (1 << i); npk++; return i; } }
    i++;
  }
  return -1;
}

/** Spins a reel of n entries to land on winner after ms, passing at least turns whole laps. */
export function sp_start(n: int, winner: int, ms: int, turns: int) {
  spn = max(1, n);
  let cur = pos / 256 % spn;
  let w = ((winner % spn) + spn) % spn;
  p0 = cur * 256;
  p1 = (cur + max(1, turns) * spn + (w - cur + spn) % spn) * 256;
  pos = p0;
  sdur = max(1, ms);
  sms = 0;
  sst = 1;
}

/** Advances the reel. Call from update(dt). */
export function sp_tick(dt: time) {
  if (sst == 2) { sst = 3; }
  if (sst != 1) { return; }
  sms = min(sdur, sms + clamp(int(dt), 0, 1000));
  let u = 1024 - muldiv(sms, 1024, sdur);              // 1 - t, 0..1024
  let e = 1024 - (u * u / 1024 * u / 1024);           // ease-out cubic
  let p = sms >= sdur ? p1 : p0 + muldiv(p1 - p0, e, 1024);
  if (p != pos) { pos = p; }
  if (sms >= sdur) { sst = 2; }
}

/** Entry under the pointer now, and how far (0..255) the reel is towards the next one. */
export function sp_pos(): int { return pos / 256 % spn; }
export function sp_frac(): int { return pos % 256; }
/** Spinning; stopped this tick (one frame: confetti); stopped. */
export function sp_spinning(): bool { return sst == 1; }
export function sp_just_done(): bool { return sst == 2; }
export function sp_done(): bool { return sst >= 2; }

/** Reel window at x, y, w wide, rows of h px: the entry before, the one under the pointer and the next, numbered
 *  from 1 (entry + 1), rolling smoothly; pointer row on a hi bar. Text in c. Call from draw() (3 text layers). */
export function sp_reel(x: int, y: int, w: int, h: int, c: color, hi: color) {
  let off = sp_frac() * h / 256;
  fill(x, y + h, w, h, hi);
  for (k in 0..3) {
    let e = (sp_pos() + spn - 1 + k) % spn;
    text(x + w / 2 - 6, y + k * h - off + (h - 7) / 2, str(e + 1), c);
  }
}
