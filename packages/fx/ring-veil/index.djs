// fx/ring-veil 0.1.0: Circular veil that opens from a chosen point: cover strips retreat along a growing circle while a band of dots rides the rim.
// No canvas: the picture and text underneath stay as they are. Two independent groups (0 and 1) so a scene can run a
// big reveal in one screen and a small repeating pulse in another.
// Contract: ringveil_strip(g, e) per cover strip (a <div> with a background colour, all the same x and width, top to bottom; clipped by the script),
// ringveil_dot(g, e) per rim dot (a small <div>), ringveil_origin(...) and ringveil_timing(...) once per group from init(),
// ringveil_step(dt) from update().

const MAXS = 16;
const MAXD = 16;

let sl: el[32];
let sy: int[32];
let sn: int[2];
let dl: el[32];
let chs: int[32];
let dn: int[2];

let ox: int[2];
let oy: int[2];
let rh: int[2];
let rxl: int[2];
let wd: int[2];
let sd: int[2];
let dly: int[2];
let grw: int[2];
let per: int[2];
let off: int[2];
let rmx: int[2];
let mst: int[2];
let last: int[2];
let loopms = 30000;
let clk = 0;

function isq(q: int): int {
  let lo = 0;
  let hi = 256;
  while (hi - lo > 1) {
    let m = (lo + hi) / 2;
    if (m * m <= q) { lo = m; } else { hi = m; }
  }
  return lo;
}

function eout(u: int): int {
  let v = clamp(1000 - u, 0, 1000);
  return 1000 - v * v / 1000 * v / 1000;
}

function paintg(g: int) {
  let ph = ((clk - off[g]) % per[g] + per[g]) % per[g];
  let fade = 300;
  let r = 0;
  let ca = mst[g];
  let p = 0;
  let live = 0;
  if (ph >= dly[g] && ph < dly[g] + grw[g]) {
    p = muldiv(ph - dly[g], 1000, grw[g]);
    r = muldiv(rmx[g], eout(p), 1000);
    live = 1;
  } else if (ph >= dly[g] + grw[g]) {
    r = rmx[g];
    ca = 0;
    if (ph >= per[g] - fade) {
      r = 0;
      ca = muldiv(mst[g], ph - (per[g] - fade), fade);
    }
  }
  let key = muldiv(r, 1024, 1) + ca * 4 + live * 2;
  if (live == 0 && key == last[g]) { return; }
  last[g] = key;
  let b = g * 16;
  let i = 0;
  while (i < sn[g]) {
    let dy = sy[b + i] + rh[g] / 2 - oy[g];
    let q = r * r - dy * dy;
    let ch = 0;
    if (q > 0) { ch = isq(q); }
    chs[b + i] = q > 0 ? ch + 1 : 0;
    let rel = ox[g] - ch - rxl[g];
    if (sd[g] == 0) { rel = ox[g] + ch - rxl[g]; }
    rel = clamp(rel, 0, wd[g]);
    let cl = 0;
    let cw = rel;
    if (sd[g] == 0) { cl = rel; cw = wd[g] - rel; }
    sl[b + i].clip_x = cl;
    sl[b + i].clip_w = max(1, cw);
    sl[b + i].alpha = cw > 0 ? ca : 0;
    i++;
  }
  let j = 0;
  while (j < dn[g] && sn[g] > 0) {
    let i = j * sn[g] / dn[g];
    let c = chs[b + i];
    let da = 0;
    if (live == 1 && c > 0) {
      da = 255 - muldiv(p, p, 1000) * 200 / 1000;
      if (j % 2 == 1) { da = da * 6 / 10; }
      let back = (j % 3) * 2;
      if (sd[g] > 0) { dl[b + j].x = ox[g] - (c - 1) + back - 1; } else { dl[b + j].x = ox[g] + (c - 1) - back - 1; }
      dl[b + j].y = sy[b + i] + rh[g] / 2 - 1;
    }
    dl[b + j].alpha = da;
    j++;
  }
}

/** Adds a cover strip to group g (0..1), max 16, top to bottom. Its rect is the strip: wide, with a background colour. */
export function ringveil_strip(g: int, e: el) {
  let k = clamp(g, 0, 1);
  if (sn[k] >= MAXS) { return; }
  sl[k * 16 + sn[k]] = e;
  sy[k * 16 + sn[k]] = e.y;
  sn[k]++;
}

/** Adds a rim dot to group g, max 16. A 2x2 <div>; it is hidden (alpha 0) until the ring runs. */
export function ringveil_dot(g: int, e: el) {
  let k = clamp(g, 0, 1);
  if (dn[k] >= MAXD) { return; }
  e.alpha = 0;
  dl[k * 16 + dn[k]] = e;
  dn[k]++;
}

/**
 * Geometry of group g. Origin (cx, cy) in px; rowh: height of each strip; rx, rw: left edge and width of the strips
 * (all strips share them); side 1 = the covered part lies left of the ring (origin on the right), 0 = right of it.
 * The rim dots ride the ring on the rows of the strips. Call after adding strips and dots.
 */
export function ringveil_origin(g: int, cx: int, cy: int, rowh: int, rx: int, rw: int, side: int) {
  let k = clamp(g, 0, 1);
  ox[k] = cx;
  oy[k] = cy;
  rh[k] = max(1, rowh);
  rxl[k] = rx;
  wd[k] = max(8, rw);
  sd[k] = clamp(side, 0, 1);
}

/**
 * Timing of group g, all in ms: the ring starts at offset + delay of every period, grows over grow (ease out) to
 * radius rmax px, then stays open until the last 300 ms of the period, when the cover fades back in.
 * mist: opacity 0..255 of the cover before the ring arrives (255 = fully hidden, lower = thin mist).
 */
export function ringveil_timing(g: int, delay: time, grow: time, period: time, offset: time, rmax: int, mist: int) {
  let k = clamp(g, 0, 1);
  grw[k] = clamp(int(grow), 200, 5000);
  per[k] = clamp(int(period), 1000, 30000);
  dly[k] = clamp(int(delay), 0, per[k] - grw[k] - 400);
  off[k] = int(offset);
  rmx[k] = clamp(rmax, 8, 250);
  mst[k] = clamp(mist, 0, 255);
  last[k] = -1;
  paintg(k);
}

/** Advances by dt (ms) and moves strips and dots. Call from update(). */
export function ringveil_step(dt: time) {
  clk = (clk + clamp(int(dt), 0, 100)) % loopms;
  let g = 0;
  while (g < 2) {
    if (sn[g] > 0) { paintg(g); }
    g++;
  }
}
