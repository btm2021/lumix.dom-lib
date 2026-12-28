// lumix/game 1.0.0: a small game frame on the card. The lib never draws: it keeps state and gives numbers.
// Up to 24 boxes (positions Q16 inside, whole px outside; speeds in px/s), one grid of up to 256 cells, keys,
// score / lives / state, a fixed 16 ms physics tick. Frame:
//   let n = g_ticks(dt);  while (n > 0) { g_tick(); ...collisions...; n--; }
// A box must not move more than its own size plus the obstacle's in one tick (16 ms), or it passes through.

import { emit } from "sys/control";

export const G_MAX = 24;
export const G_STEP = 16;

// edge behaviour of a box (g_mode)
export const G_BOUNCE = 0;
export const G_STOP = 1;
export const G_WRAP = 2;
export const G_GONE = 3;   // killed once it is fully outside
export const G_FREE = 4;

// sides, as bits (g_edges, g_bounce)
export const G_LEFT = 1;
export const G_RIGHT = 2;
export const G_TOP = 4;
export const G_BOTTOM = 8;

// key codes of the card (sys/input passes the code to a handler with one parameter)
export const G_K1 = 1;
export const G_K2 = 2;
export const G_K3 = 3;
export const G_K4 = 4;
export const G_KLEFT = 5;
export const G_KRIGHT = 6;
export const G_KUP = 7;
export const G_KDOWN = 8;
export const G_KOK = 9;
export const G_KBACK = 10;

export const G_WAIT = 0;
export const G_PLAY = 1;
export const G_OVER = 2;

let ready = false;
let fw = 0;              // field, Q16
let fh = 0;
let px: int[24];
let py: int[24];
let vx: int[24];         // Q16 px per tick
let vy: int[24];
let bw: int[24];         // Q16
let bh: int[24];
let live: byte[24];
let mode: byte[24];
let grav: byte[24];
let edge: byte[24];
let ax = 0;              // gravity, Q16 px per tick per tick
let ay = 0;
let acc = 0;             // ms not yet ticked
let cell: byte[256];
let cols = 0;
let rows = 0;
let gx = 0;              // grid origin and cell size, Q16
let gy = 0;
let cw = 0;
let ch = 0;
let full = 0;            // non-empty cells
let held: int[11];       // ms left of "held", per key code
let pend = 0;            // keys pressed since the last tick (bits)
let down = 0;            // keys pressed, seen by this tick
let holdms = 200;
let idle = 0;
let score = 0;
let lives = 0;
let state = 0;

/** Clears everything: field w x h px, random seed. */
export function g_reset(w: int, h: int, sd: int) {
  fw = w << 16;
  fh = h << 16;
  setall(live, 0);
  setall(cell, 0);
  setall(held, 0);
  cols = 0; rows = 0; full = 0;
  ax = 0; ay = 0; acc = 0;
  pend = 0; down = 0; idle = 1000000;
  score = 0; lives = 0; state = G_WAIT;
  seed(sd);
  ready = true;
}

export function g_ok(): bool { return ready; }

/** Random int in lo..hi (both included); the seed is g_reset's. */
export function g_rand(lo: int, hi: int): int { return lo + rand(max(1, hi - lo + 1)); }

// ---- boxes

function has(i: int): bool { return i >= 0 && i < G_MAX && live[i] != 0; }

// px/s -> Q16 px per tick
function perTick(v: int): int { return muldiv(clamp(v, -2000, 2000), 1048576, 1000); }

/** A new box (px), bouncing at the edges, no speed, no gravity. Returns its id 0..23, or -1 when all are taken. */
export function g_spawn(x: int, y: int, w: int, h: int): int {
  for (let i = 0; i < G_MAX; i++) {
    if (live[i] == 0) {
      live[i] = 1; mode[i] = G_BOUNCE; grav[i] = 0; edge[i] = 0;
      px[i] = x << 16; py[i] = y << 16;
      bw[i] = max(1, w) << 16; bh[i] = max(1, h) << 16;
      vx[i] = 0; vy[i] = 0;
      return i;
    }
  }
  return -1;
}

export function g_kill(i: int) { if (has(i)) { live[i] = 0; } }
export function g_alive(i: int): bool { return has(i); }

/** mode: G_BOUNCE G_STOP G_WRAP G_GONE G_FREE; falls: gravity acts on it. */
export function g_mode(i: int, m: int, falls: bool) {
  if (has(i)) { mode[i] = m; grav[i] = falls ? 1 : 0; }
}

export function g_pos(i: int, x: int, y: int) { if (has(i)) { px[i] = x << 16; py[i] = y << 16; } }
export function g_vel(i: int, x: int, y: int) { if (has(i)) { vx[i] = perTick(x); vy[i] = perTick(y); } }

/** Gravity in px/s per second. */
export function g_gravity(x: int, y: int) {
  ax = muldiv(clamp(x, -4000, 4000), 16777, 1000);
  ay = muldiv(clamp(y, -4000, 4000), 16777, 1000);
}

export function g_x(i: int): int { return has(i) ? px[i] >> 16 : 0; }
export function g_y(i: int): int { return has(i) ? py[i] >> 16 : 0; }
export function g_vx(i: int): int { return has(i) ? muldiv(vx[i], 1000, 1048576) : 0; }
export function g_vy(i: int): int { return has(i) ? muldiv(vy[i], 1000, 1048576) : 0; }

/** Sides of the field box i touched or crossed in the last tick (bits G_LEFT...). */
export function g_edges(i: int): int { return has(i) ? edge[i] : 0; }

// ---- ticks

/** How many 16 ms ticks this frame owes (at most 4: a longer stall is dropped). Call g_tick() that many times. */
export function g_ticks(dt: time): int {
  acc += clamp(int(dt), 0, 1000);
  let n = acc / G_STEP;
  acc -= n * G_STEP;
  return min(n, 4);
}

// one axis of one box: p, v, size s, limit f -> the edge bits (1 low side, 2 high side); the result goes to ep / ev
let ep = 0;
let ev = 0;
function side(p: int, v: int, s: int, f: int, m: int): int {
  ep = p; ev = v;
  let hi = f - s;
  let e = p <= 0 ? 1 : (p >= hi ? 2 : 0);
  if (e == 0 || m == G_FREE || m == G_GONE) { return e; }
  if (m == G_WRAP) {
    if (p < -s) { ep = f; } else if (p > f) { ep = -s; }
    return e;
  }
  ep = e == 1 ? 0 : hi;
  if (m == G_STOP) { ev = 0; } else { ev = e == 1 ? abs(v) : -abs(v); }
  return e;
}

/** One physics tick of 16 ms: gravity, motion, edges; the keys pressed since the last tick become g_pressed(). */
export function g_tick() {
  for (let i = 0; i < G_MAX; i++) {
    if (live[i] == 0) { continue; }
    if (grav[i] != 0) { vx[i] += ax; vy[i] += ay; }
    let m = mode[i];
    let e = side(px[i] + vx[i], vx[i], bw[i], fw, m);
    px[i] = ep; vx[i] = ev;
    let f = side(py[i] + vy[i], vy[i], bh[i], fh, m);
    py[i] = ep; vy[i] = ev;
    edge[i] = e | (f << 2);
    if (m == G_GONE && (px[i] + bw[i] < 0 || px[i] > fw || py[i] + bh[i] < 0 || py[i] > fh)) { live[i] = 0; }
  }
  for (let k = 1; k <= 10; k++) { if (held[k] > 0) { held[k] -= G_STEP; } }
  down = pend;
  pend = 0;
  if (idle < 1000000) { idle += G_STEP; }
}

// ---- collisions

/** Do boxes a and b overlap? */
export function g_hit(a: int, b: int): bool {
  return has(a) && has(b) && hit(px[a], py[a], bw[a], bh[a], px[b], py[b], bw[b], bh[b]);
}

// push box a out of the box (x, y, w, h) along the shorter overlap and turn its speed away; returns a's side that hit
function solve(a: int, x: int, y: int, w: int, h: int): int {
  let ox = min(px[a] + bw[a], x + w) - max(px[a], x);
  let oy = min(py[a] + bh[a], y + h) - max(py[a], y);
  if (ox < oy) {
    if (px[a] + bw[a] / 2 < x + w / 2) { px[a] -= ox; vx[a] = -abs(vx[a]); return G_RIGHT; }
    px[a] += ox; vx[a] = abs(vx[a]); return G_LEFT;
  }
  if (py[a] + bh[a] / 2 < y + h / 2) { py[a] -= oy; vy[a] = -abs(vy[a]); return G_BOTTOM; }
  py[a] += oy; vy[a] = abs(vy[a]); return G_TOP;
}

/** Box a bounces off box b (b stays): 0 = no contact, else the side of a that hit. */
export function g_bounce(a: int, b: int): int {
  if (!g_hit(a, b)) { return 0; }
  return solve(a, px[b], py[b], bw[b], bh[b]);
}

// ---- grid

/** A grid of c x r cells (c * r <= 256) of w x h px at (x, y), all empty. */
export function g_grid(x: int, y: int, c: int, r: int, w: int, h: int) {
  gx = x << 16; gy = y << 16;
  cols = clamp(c, 1, 256);
  rows = clamp(r, 1, 256 / cols);
  cw = max(1, w) << 16; ch = max(1, h) << 16;
  setall(cell, 0);
  full = 0;
}

/** Value of cell (c, r), 0 = empty or outside. */
export function g_cell(c: int, r: int): int {
  return c >= 0 && c < cols && r >= 0 && r < rows ? cell[r * cols + c] : 0;
}

export function g_set(c: int, r: int, v: int) {
  if (c < 0 || c >= cols || r < 0 || r >= rows) { return; }
  let i = r * cols + c;
  let n = clamp(v, 0, 255);
  full += (n != 0 ? 1 : 0) - (cell[i] != 0 ? 1 : 0);
  cell[i] = n;
}

/** Number of non-empty cells. */
export function g_cells(): int { return full; }

/** Box i against the grid: bounces off the non-empty cell it overlaps most and returns that cell (r * cols + c),
 * or -1. The cell is not changed. */
export function g_grid_hit(i: int): int {
  if (!has(i) || full == 0) { return -1; }
  let c0 = max(0, (px[i] - gx) / cw);
  let c1 = min(cols - 1, (px[i] + bw[i] - 1 - gx) / cw);
  let r0 = max(0, (py[i] - gy) / ch);
  let r1 = min(rows - 1, (py[i] + bh[i] - 1 - gy) / ch);
  let best = -1;
  let area = 0;
  for (let r = r0; r <= r1; r++) {
    for (let c = c0; c <= c1; c++) {
      if (cell[r * cols + c] == 0) { continue; }
      let x = gx + c * cw;
      let y = gy + r * ch;
      let ox = min(px[i] + bw[i], x + cw) - max(px[i], x);
      let oy = min(py[i] + bh[i], y + ch) - max(py[i], y);
      let a = min(max(0, ox >> 12), 32767) * min(max(0, oy >> 12), 32767);
      if (a > area) {
        area = a;
        best = r * cols + c;
      }
    }
  }
  if (best >= 0) { solve(i, gx + best % cols * cw, gy + best / cols * ch, cw, ch); }
  return best;
}

// ---- keys. The card reports presses only (no release): a key counts as held for g_hold_ms() after each press.

/** Call from key(...) handlers with the code. */
export function g_key(code: int) {
  if (code < 1 || code > 10) { return; }
  held[code] = holdms;
  pend |= 1 << code;
  idle = 0;
}

export function g_hold_ms(ms: int) { holdms = clamp(ms, G_STEP, 5000); }
export function g_held(code: int): bool { return code >= 1 && code <= 10 && held[code] > 0; }
/** True for the one tick after a press. */
export function g_pressed(code: int): bool { return code >= 1 && code <= 10 && (down >> code & 1) != 0; }
/** Ms since the last key (1000000 = none yet): for self-play. */
export function g_idle(): int { return idle; }

// ---- score, lives, state

export function g_start(n: int) { score = 0; lives = clamp(n, 1, 99); state = G_PLAY; }
export function g_wait() { state = G_WAIT; }
export function g_play() { state = G_PLAY; }
export function g_over() { state = G_OVER; }
export function g_state(): int { return state; }
export function g_score(): int { return score; }
export function g_add(n: int) { score = clamp(score + clamp(n, -999999, 999999), 0, 999999); }
export function g_lives(): int { return lives; }

/** Takes a life; at 0 the state is G_OVER. Returns the lives left. */
export function g_lose(): int {
  if (lives > 0) { lives--; }
  if (lives == 0) { state = G_OVER; }
  return lives;
}

/** Reports the score outside (sys/control emit "score"); call on events (game over), not every frame. */
export function g_report() { emit("score", score); }
