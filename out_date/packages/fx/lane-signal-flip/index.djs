// fx/lane-signal-flip 0.1.0: a row of 1 to 4 lane signal cells flips one by one from a red cross to a green arrow, then glows together (opaque canvas, card VM).
// Each cell squeezes to nothing in 160 ms (ease-in), swaps its symbol, opens to 108% in 220 ms (ease-out) and settles to 100% in 80 ms.
// Cells still showing the cross breathe between four shades (a step every 120 ms) until their turn.
// Cells start 450 ms apart; after the last one the whole row brightens for 300 ms and then keeps a soft glow until the loop restarts.
export enum Dir { down, right, up, left }
export enum Tint { classic, amber, violet }

const GAP = 450;
let W = 192;
let H = 64;
let N = 3;
let D = 0;
let T = 0;
let S0 = 600;
let PA = 0;
let cycle = 6000;
let elapsed = 0;

/** Size in pixels, cells 1..4, arrow direction, colour set, first flip at start ms, extra wait after the first cell, loop length. */
export function setup(w: int, h: int, count: int, dirv: int, tintv: int, start: int, pause: int, period: int) {
  W = max(16, w);
  H = max(12, h);
  N = clamp(count, 1, 4);
  D = clamp(dirv, 0, 3);
  T = clamp(tintv, 0, 2);
  S0 = clamp(start, 0, 20000);
  PA = clamp(pause, 0, 10000);
  cycle = clamp(period, 2000, 60000);
  elapsed = 0;
}

/** Advance on the app clock, ignoring stalls beyond 100 ms. */
export function step(dt: time) {
  elapsed = (elapsed + clamp(int(dt), 0, 100)) % cycle;
}

// Moment cell i starts to flip.
function t0(i: int): int {
  return S0 + i * GAP + (i > 0 ? PA : 0);
}

// Width of cell i in permille of its slot (0..1080).
function wf(i: int): int {
  let u = elapsed - t0(i);
  if (u < 0) { return 1000; }
  if (u < 160) {
    let e = u * 1000 / 160;
    return 1000 - e * e / 1000;
  }
  if (u < 380) {
    let r = 1000 - (u - 160) * 1000 / 220;
    let g = 1000 - r * r / 1000 * r / 1000;
    return g * 108 / 100;
  }
  if (u < 460) { return 1080 - (u - 380); }
  return 1000;
}

// Draw one cell: housing, then a cross (state 0) or an arrow (state 1), squeezed to f permille of the slot width.
function cell(cx: int, y0: int, s: int, f: int, arrow: int, lvl: int, xl: int) {
  let hw = muldiv(s, f, 2000);
  if (hw < 1) { return; }
  let rim = T == 0 ? (lvl == 0 ? #5a5a5a : (lvl == 1 ? #1c9a52 : #8dffb8)) : (T == 1 ? (lvl == 0 ? #5a5a5a : (lvl == 1 ? #1a9ab0 : #9af0ff)) : (lvl == 0 ? #5a5a5a : (lvl == 1 ? #8fc21d : #e4ff8a)));
  let ink = T == 0 ? (lvl == 0 ? #2fcf70 : (lvl == 1 ? #3dff8a : #d6ffe6)) : (T == 1 ? (lvl == 0 ? #21c4de : (lvl == 1 ? #38e8ff : #dcfaff)) : (lvl == 0 ? #a6e22e : (lvl == 1 ? #c4ff3d : #f6ffd0)));
  let red = T == 0 ? (xl == 0 ? #ff2a1a : (xl == 1 ? #dd2416 : (xl == 2 ? #b81c12 : #92140c))) : (T == 1 ? (xl == 0 ? #ffb000 : (xl == 1 ? #dd9800 : (xl == 2 ? #b87c00 : #926000))) : (xl == 0 ? #ff3ad2 : (xl == 1 ? #dd30b4 : (xl == 2 ? #b82796 : #921e78))));
  let hb = arrow == 0 ? (T == 0 ? #2a0a06 : (T == 1 ? #2a1c00 : #2a0630)) : (T == 0 ? #07281a : (T == 1 ? #052a30 : #1e2a06));
  fill(cx - hw, y0, 2 * hw, s, hb);
  fill(cx - hw, y0, 2 * hw, 2, rim);
  fill(cx - hw, y0 + s - 2, 2 * hw, 2, rim);
  if (hw >= 3) {
    fill(cx - hw, y0, 2, s, rim);
    fill(cx + hw - 2, y0, 2, s, rim);
  }
  let mg = max(3, s / 7);
  let m = s - 2 * mg;
  let cy = y0 + s / 2;
  let k = 0;
  if (arrow == 0) {
    let th = max(3, m / 5);
    while (k < m) {
      let xa = muldiv(k * (m - th) / m - m / 2, f, 1000);
      let xb = muldiv((m - th) - k * (m - th) / m - m / 2, f, 1000);
      let tw = max(1, muldiv(th, f, 1000));
      fill(cx + xa, y0 + mg + k, tw, 2, red);
      fill(cx + xb, y0 + mg + k, tw, 2, red);
      k = k + 2;
    }
  } else {
    let sh = max(4, m / 3);
    let hs = m / 2;
    while (k < m) {
      let hf = k < hs ? sh / 2 : (m - k) * (m / 2) / (m - hs);
      let a = D == 2 || D == 3 ? m - 1 - k : k;
      if (D == 0 || D == 2) {
        let wv = muldiv(2 * hf, f, 1000);
        fill(cx - wv / 2, y0 + mg + (D == 2 ? a - 1 : a), max(1, wv), 2, ink);
      } else {
        let xl = cx + muldiv(a - m / 2, f, 1000);
        fill(D == 3 ? xl - 1 : xl, cy - hf, max(1, muldiv(2, f, 1000)), max(1, 2 * hf), ink);
      }
      k = k + 2;
    }
  }
}

/** Draw from current state; only the cell strip is repainted. */
export function paint() {
  let s = min(H, W * 10 / (10 * N + N - 1));
  let g = s / 10;
  let x0 = (W - N * s - (N - 1) * g) / 2;
  let y0 = (H - s) / 2;
  let tl = t0(N - 1) + 460;
  let lvl = elapsed < tl ? 0 : (elapsed < tl + 300 ? 2 : 1);
  let q = (elapsed / 120) % 6;
  let br = q <= 3 ? q : 6 - q;
  let i = 0;
  while (i < N) {
    let sx = x0 + i * (s + g);
    fill(sx - g, y0, s + 2 * g, s, #000000);
    cell(sx + s / 2, y0, s, wf(i), elapsed - t0(i) >= 160 ? 1 : 0, lvl, elapsed < t0(i) ? br : 0);
    i++;
  }
}
