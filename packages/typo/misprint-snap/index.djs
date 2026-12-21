// typo/misprint-snap 0.1.0: three ink layers of one word slide in out of register, converge in 2 px steps, flash white, settle with 1 px fringes.
// Contract: misprintsnap_add(e) in groups of three (bottom layer first, top layer last; up to three words), misprintsnap_mark(e) up to four registration marks,
// misprintsnap_setup(gap, hold, period, tint, reach) once from init(), misprintsnap_step(dt) from update().
// Element i is layer i%3 of its word. Layer 0 comes from the left, layer 1 from the right, layer 2 from below. Marks blink twice at the snap.
let es: el[9];
let bx: int[9];
let by: int[9];
let ms: el[4];
let n = 0;
let nm = 0;
let t = 0;
let per = 30000;
let gap = 8;
let hold = 600;
let tint = 0;
let reach = 96;

// ease out (cubic) on 0..1000
function eout(u: int): int {
  let v = 1000 - clamp(u, 0, 1000);
  return 1000 - v * v / 1000 * v / 1000;
}
// round toward zero to a multiple of 2 (game-pixel steps)
function q2(v: int): int {
  if (v < 0) { return 0 - ((0 - v) / 2) * 2; }
  return (v / 2) * 2;
}
function ink(i: int): color {
  if (tint == 1) { return i == 0 ? #ff7a00 : (i == 1 ? #20e060 : #ffe030); }
  if (tint == 2) { return i == 0 ? #34e0ff : (i == 1 ? #ff2d95 : #ffe030); }
  return i == 0 ? #ff2d95 : (i == 1 ? #3d7bff : #ffe030);
}
function main(): color {
  if (tint == 1) { return #fff4d6; }
  if (tint == 2) { return #e8fbff; }
  return #ffffff;
}

export function misprintsnap_add(e: el) {
  if (n >= 9) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}
export function misprintsnap_mark(e: el) {
  if (nm >= 4) { return; }
  ms[nm] = e;
  e.alpha = 0;
  nm++;
}

/**
 * gap = px the layers stand apart (2..16, default 8); hold = ms standing apart after sliding in (0..20000);
 * period = ms of one loop (4000..60000); tint = ink set 0..2; reach = px they slide in from (16..160).
 */
export function misprintsnap_setup(g: int, h: int, period: int, tn: int, r: int) {
  gap = clamp(g, 2, 16);
  hold = clamp(h, 0, 20000);
  per = clamp(period, 4000, 60000);
  tint = clamp(tn, 0, 2);
  reach = clamp(r, 16, 160);
  t = 0;
}

export function misprintsnap_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % per;
  let t1 = 400;
  let t2 = 400 + hold;
  let t3 = t2 + 1400;
  let t4 = t3 + 120;
  let ox = 0;
  let oy = 0;
  let flash = 0;
  let i = 0;
  while (i < n) {
        let ly = i % 3;
    let rx = ly == 0 ? 0 - gap : (ly == 1 ? gap : 0);
    let ry = ly == 2 ? gap / 2 : 0;
    let fx = ly == 0 ? 0 - reach : (ly == 1 ? reach : 0);
    let fy = ly == 2 ? reach : 0;
    if (t < t1) {
      let k = eout(t * 1000 / 400);
      ox = rx + fx * (1000 - k) / 1000;
      oy = ry + fy * (1000 - k) / 1000;
    } else if (t < t2) {
      ox = rx; oy = ry;
    } else if (t < t3) {
      let k = eout((t - t2) * 1000 / 1400);
      ox = q2(rx * (1000 - k) / 1000);
      oy = q2(ry * (1000 - k) / 1000);
    } else {
      // settled: bottom layers breathe 1 px in turn every 3 s
      let s = ((t - t4) / 3000) % 2;
      let f = ly == 2 ? 0 : (ly == 0 ? (s == 0 ? 0 - 1 : 1) : (s == 0 ? 1 : 0 - 1));
      if (t < t4) { f = 0; }
      ox = f; oy = 0;
    }
    es[i].x = bx[i] + ox;
    es[i].y = by[i] + oy;
    if (t >= t3 && t < t4) {
      es[i].color = #ffffff;
    } else if (t >= t4 && ly == 2) {
      es[i].color = main();
    } else {
      es[i].color = ink(ly);
    }
    i++;
  }
  // registration marks: dark until the snap, two blinks, then a dim steady cross with a slow beat
  let a = 0;
  if (t >= t3) {
    let d = t - t3;
    if (d < 720) { a = (d / 180) % 2 == 0 ? 255 : 40; }
    else { a = ((t - t3) % 3000) < 150 ? 255 : 90; }
  }
  i = 0;
  while (i < nm) {
    ms[i].alpha = a;
    i++;
  }
}
