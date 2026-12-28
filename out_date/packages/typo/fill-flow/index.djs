// typo/fill-flow 0.1.0: the fill picture streams in one of 8 directions, wrapping on the tile size (seamless).
// Contract: fillflow_add(e) (<= 32), fillflow_setup(dir, speed, tile_w, tile_h), fillflow_step(dt).

export enum FlowDir { right, down_right, down, down_left, left, up_left, up, up_right }

let es: el[32];
let n = 0;
let px = 0;         // 1/1000 px
let py = 0;
let vx = 0;         // 1/1000 px per ms
let vy = 0;
let tw = 64;
let th = 32;

export function fillflow_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let fx = px / 1000;
  let fy = py / 1000;
  let i = 0;
  while (i < n) {
    es[i].fill_x = fx;
    es[i].fill_y = fy;
    i++;
  }
}

/** dir: 0 right .. 7 up-right (the picture moves that way); speed: px per second; tile_w, tile_h: size of the fill picture. */
export function fillflow_setup(dir: int, speed: int, tile_w: int, tile_h: int) {
  let d = clamp(dir, 0, 7);
  let s = clamp(speed, 1, 120);
  let dx = 0;
  let dy = 0;
  if (d == 0 || d == 1 || d == 7) { dx = 0 - 1; }
  if (d == 3 || d == 4 || d == 5) { dx = 1; }
  if (d == 1 || d == 2 || d == 3) { dy = 0 - 1; }
  if (d == 5 || d == 6 || d == 7) { dy = 1; }
  vx = dx * s;      // the map offset moves against the picture
  vy = dy * s;
  if (dx != 0 && dy != 0) { vx = vx * 707 / 1000; vy = vy * 707 / 1000; }
  tw = clamp(tile_w, 1, 1024);
  th = clamp(tile_h, 1, 4096);
  px = 0;
  py = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillflow_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  px = (px + vx * d) % (tw * 1000);
  py = (py + vy * d) % (th * 1000);
  if (px < 0) { px += tw * 1000; }
  if (py < 0) { py += th * 1000; }
  paint();
}
