// lumix/game2d 0.1.0: the small engine of a sign game on a canvas: a pool of 24 boxes (sprites drawn as rects) with
// velocity, gravity and walls; AABB overlap between boxes; a tile map (byte per cell, 0 = empty) the boxes collide with;
// a camera that scrolls; score, best, lives and a game mode with its own clock. Positions are 1/256 px integers, speeds
// px per second: same input, same frames (deterministic). Keys come from sys/input (kind: game) in the scene:
// key(left, …) calls g2_vel(); a sign without keys runs a demo AI (see the test scene). Draw with g2_paint* from draw().

const N = 24;

let ex: int[24];       // x, y in 1/256 px
let ey: int[24];
let evx: int[24];      // px per second
let evy: int[24];
let ew: int[24];       // size in px
let eh: int[24];
let ek: int[24];       // kind (0 = free slot)
let ef: int[24];       // flags (G_* below) | 256 on the ground (set by g2_step)
let top = 0;           // 1 + the highest slot in use (loops stop there)
let grav = 0;          // px per second per second
let ww = 192;          // world size in px
let wh = 64;
let mc = 0;            // map columns, rows, tile px
let mr = 0;
let ts = 8;
let tmap: byte[2048];
let rowc: int[32];     // non-empty cells per map row (painting skips empty rows)
let cam = 0;           // camera x in px
let sc = 0;
let best = 0;
let lives = 0;
let mode = 0;
let mms = 0;           // ms in the mode

/** Flags of a box: gravity pulls it, it stops at solid tiles, it bounces off the world's walls, it is removed when it
 *  leaves the world. Add them: G_GRAV + G_TILES. */
export const G_GRAV = 1;
export const G_TILES = 2;
export const G_BOUNCE = 4;
export const G_CULL = 8;

/** World size in px (walls of G_BOUNCE, end of G_CULL) and gravity in px/s^2 (e.g. 400). Clears the boxes. */
export function g2_world(w: int, h: int, gravity: int) {
  ww = max(1, w);
  wh = max(1, h);
  grav = gravity;
  for (i in 0..24) { ek[i] = 0; }
  top = 0;
  cam = 0;
}

/** New box of kind k (1..255) at x, y (px) of w x h with flags f; returns its id 0..23, -1 when all are in use. */
export function g2_spawn(k: int, x: int, y: int, w: int, h: int, f: int): int {
  let i = 0;
  while (i < N) {
    if (ek[i] == 0) {
      ek[i] = clamp(k, 1, 255);
      ex[i] = x * 256;
      ey[i] = y * 256;
      evx[i] = 0;
      evy[i] = 0;
      ew[i] = max(1, w);
      eh[i] = max(1, h);
      ef[i] = f & 255;
      top = max(top, i + 1);
      return i;
    }
    i++;
  }
  return -1;
}

function live(i: int): bool { return i >= 0 && i < N && ek[i] != 0; }

/** Removes box i. */
export function g2_kill(i: int) { if (live(i)) { ek[i] = 0; } }
/** Box i is in use; its kind (0 free). */
export function g2_alive(i: int): bool { return live(i); }
export function g2_kind(i: int): int { return live(i) ? ek[i] : 0; }
/** Velocity of box i in px per second. */
export function g2_vel(i: int, vx: int, vy: int) { if (live(i)) { evx[i] = vx; evy[i] = vy; } }
/** Moves box i to x, y px. */
export function g2_pos(i: int, x: int, y: int) { if (live(i)) { ex[i] = x * 256; ey[i] = y * 256; } }
/** Position (px), velocity (px/s) of box i. */
export function g2_x(i: int): int { return live(i) ? ex[i] >> 8 : 0; }
export function g2_y(i: int): int { return live(i) ? ey[i] >> 8 : 0; }
export function g2_vx(i: int): int { return live(i) ? evx[i] : 0; }
export function g2_vy(i: int): int { return live(i) ? evy[i] : 0; }
/** Box i stands on a solid tile or the world's floor (after the last g2_step). */
export function g2_ground(i: int): bool { return live(i) && (ef[i] & 256) != 0; }

/** Tile map of cols x rows (cols * rows <= 2048, rows <= 32) of tile px each; all cells empty. */
export function g2_map(cols: int, rows: int, tile: int) {
  mr = clamp(rows, 1, 32);
  mc = clamp(cols, 1, 2048 / mr);
  ts = max(1, tile);
  setall(tmap, 0);
  for (r in 0..32) { rowc[r] = 0; }
}

/** Sets cell c, r to v (0 empty, 1..255 solid of kind v). */
export function g2_tile(c: int, r: int, v: int) {
  if (c < 0 || r < 0 || c >= mc || r >= mr) { return; }
  let i = r * mc + c;
  let o = tmap[i];
  let n = clamp(v, 0, 255);
  if (o == 0 && n != 0) { rowc[r] += 1; }
  if (o != 0 && n == 0) { rowc[r] -= 1; }
  tmap[i] = n;
}

/** Fills cells c0..c1, r0..r1 (inclusive) with v. */
export function g2_tiles_rect(c0: int, r0: int, c1: int, r1: int, v: int) {
  let r = r0;
  while (r <= r1) {
    let c = c0;
    while (c <= c1) { g2_tile(c, r, v); c++; }
    r++;
  }
}

/** Tile value at world pixel x, y (0 outside the map). */
export function g2_tile_at(x: int, y: int): int {
  if (x < 0 || y < 0) { return 0; }
  let c = x / ts;
  let r = y / ts;
  if (c >= mc || r >= mr) { return 0; }
  return tmap[r * mc + c];
}

// a solid tile under any cell the box at px x, y (w x h) covers (one flat loop over the cells: nesting is bounded)
function solid_at(x: int, y: int, w: int, h: int): bool {
  let c0 = max(0, x / ts);
  let r0 = max(0, y / ts);
  let c1 = (x + w - 1) / ts;
  let r1 = (y + h - 1) / ts;
  c1 = min(mc - 1, c1);
  r1 = min(mr - 1, r1);
  let nc = c1 - c0 + 1;
  let n = nc * (r1 - r0 + 1);
  let k = 0;
  while (k < n) {
    let i = (r0 + k / nc) * mc + c0;
    i += k % nc;
    let t = tmap[i];
    if (t != 0) { return true; }
    k++;
  }
  return false;
}

// moves box i by dx, dy (1/256 px) against the tiles, one axis at a time
function move_tiles(i: int, dx: int, dy: int) {
  let nx = ex[i] + dx;
  let hx = dx != 0 && solid_at(nx >> 8, ey[i] >> 8, ew[i], eh[i]);
  if (hx) {
    let right = (((nx >> 8) + ew[i]) / ts * ts - ew[i]) * 256;
    let left = ((nx >> 8) / ts + 1) * ts * 256;
    nx = dx > 0 ? right : left;
    evx[i] = 0;
  }
  ex[i] = nx;
  let ny = ey[i] + dy;
  let hy = dy != 0 && solid_at(ex[i] >> 8, ny >> 8, ew[i], eh[i]);
  if (hy) {
    let down = (((ny >> 8) + eh[i]) / ts * ts - eh[i]) * 256;
    let up = ((ny >> 8) / ts + 1) * ts * 256;
    ny = dy > 0 ? down : up;
    if (dy > 0) { ef[i] = ef[i] | 256; }
    evy[i] = 0;
  }
  ey[i] = ny;
}

// walls and culling of box i
function bounds(i: int, f: int) {
  let x = ex[i] >> 8;
  let y = ey[i] >> 8;
  if ((f & 4) != 0) {
    if (x < 0) { ex[i] = 0; evx[i] = abs(evx[i]); }
    if (x + ew[i] > ww) { ex[i] = (ww - ew[i]) * 256; evx[i] = 0 - abs(evx[i]); }
    if (y < 0) { ey[i] = 0; evy[i] = abs(evy[i]); }
    if (y + eh[i] > wh) { ey[i] = (wh - eh[i]) * 256; evy[i] = 0 - abs(evy[i]); ef[i] = ef[i] | 256; }
  }
  let out = x + ew[i] < 0 || x > ww || y > wh || y + eh[i] < -64;
  if ((f & 8) != 0 && out) { ek[i] = 0; }
}

/** Moves every box by dt: gravity, tiles, walls, culling. Call from update(dt) (~60-200 steps a box on the host). */
export function g2_step(dt: time) {
  let d = clamp(int(dt), 0, 50);
  mms = min(0x3FFFFFFF, mms + d);
  let i = 0;
  while (i < top) {
    let f = ef[i] & 255;
    if (ek[i] == 0) { i++; continue; }
    if ((f & 1) != 0) { evy[i] += grav * d / 1000; }
    let dx = evx[i] * d * 256 / 1000;
    let dy = evy[i] * d * 256 / 1000;
    ef[i] = f;
    if ((f & 2) != 0) { move_tiles(i, dx, dy); } else { ex[i] += dx; ey[i] += dy; }
    bounds(i, f);
    i++;
  }
}

/** Boxes a and b overlap. */
export function g2_hit(a: int, b: int): bool {
  if (!live(a) || !live(b) || a == b) { return false; }
  return hit(ex[a] >> 8, ey[a] >> 8, ew[a], eh[a], ex[b] >> 8, ey[b] >> 8, ew[b], eh[b]);
}

/** First box of kind k overlapping box i (-1 none): coins taken, enemies touched. */
export function g2_first(i: int, k: int): int {
  if (!live(i)) { return -1; }
  let j = 0;
  while (j < top) {
    if (ek[j] == k && j != i && g2_hit(i, j)) { return j; }
    j++;
  }
  return -1;
}

/** Boxes of kind k alive. */
export function g2_count(k: int): int {
  let n = 0;
  let j = 0;
  while (j < top) { if (ek[j] == k) { n++; } j++; }
  return n;
}

/** Camera left edge in world px (clamped to the world), and a follow that keeps box i between margin px of the edges
 *  of a view vw px wide. */
export function g2_cam(x: int) { cam = clamp(x, 0, max(0, ww - 1)); }
export function g2_follow(i: int, vw: int, margin: int) {
  if (!live(i)) { return; }
  let x = ex[i] >> 8;
  if (x - cam > vw - margin) { cam = x - (vw - margin); }
  if (x - cam < margin) { cam = x - margin; }
  cam = clamp(cam, 0, max(0, ww - vw));
}
export function g2_cam_x(): int { return cam; }

/** Score, best (kept for the scene's life), lives, game mode (the scene's own numbers) and ms in the mode. */
export function g2_score_add(n: int) { sc += n; if (sc > best) { best = sc; } }
export function g2_score_set(n: int) { sc = n; if (sc > best) { best = sc; } }
export function g2_score(): int { return sc; }
export function g2_best(): int { return best; }
export function g2_lives_set(n: int) { lives = n; }
export function g2_lives_add(n: int) { lives = max(0, lives + n); }
export function g2_lives(): int { return lives; }
export function g2_mode_set(m: int) { mode = m; mms = 0; }
export function g2_mode(): int { return mode; }
export function g2_mode_ms(): int { return mms; }

/** Draws every box of kind k as a filled rect in colour c, through the camera (call from draw()). */
export function g2_paint(k: int, c: color) {
  let i = 0;
  while (i < top) {
    if (ek[i] == k) { fill((ex[i] >> 8) - cam, ey[i] >> 8, ew[i], eh[i], c); }
    i++;
  }
}

/** Draws the tiles through the camera, view vw px wide: value 1 in c1, 2 in c2, 3 and up in c3 (runs of equal cells
 *  in a row are one fill; empty rows are skipped; ~10 steps a visible cell on the host). */
export function g2_paint_tiles(vw: int, c1: color, c2: color, c3: color) {
  let a = max(0, cam / ts);
  let b = min(mc, (cam + vw) / ts + 1);
  let r = 0;
  while (r < mr) {
    if (rowc[r] > 0) {
      let base = r * mc;
      let col = a;
      while (col < b) {
        let v = tmap[base + col];
        let s = col;
        col++;
        while (col < b && tmap[base + col] == v) { col++; }
        if (v != 0) { fill(s * ts - cam, r * ts, (col - s) * ts, ts, v == 1 ? c1 : v == 2 ? c2 : c3); }
      }
    }
    r++;
  }
}
