// typo/extrude-grow 0.1.0: N copies behind the face become an extruded slab that grows out, shaded, then sinks back.
// Contract: extrudegrow_add(e) per depth copy in scene order (far first, <= 12), extrudegrow_face(e), extrudegrow_setup(...), extrudegrow_step(dt).

export enum ExtrudeDir { down_right, down_left, up_right, up_left }

let cs: el[12];
let cx: int[12];
let cy: int[12];
let fc: el[1];
let fx = 0;
let fy = 0;
let n = 0;
let hasf = false;
let sd: color = #c03000;
let dp: color = #200400;
let dx = 1;
let dy = 1;
let per = 5200;
let t = 0;

export function extrudegrow_add(e: el) {
  if (n >= 12) { return; }
  cs[n] = e; cx[n] = e.x; cy[n] = e.y;
  n++;
}
export function extrudegrow_face(e: el) { fc[0] = e; fx = e.x; fy = e.y; hasf = true; }

function backout(u: int): int {            // 0..1000 -> 0..~1080..1000
  let v = clamp(u, 0, 1000);
  let q = v - 1000;
  return 1000 + muldiv(muldiv(q, q, 1000), muldiv(q, 2700, 1000) + 1700, 1000);
}

function paint() {
  let grow = 650;
  let sink = 500;
  let g = 1000;                            // depth 0..1000
  if (t < grow) { g = backout(muldiv(t, 1000, grow)); }
  else if (t > per - sink - 300) { let u = muldiv(t - (per - sink - 300), 1000, sink); g = 1000 - clamp(muldiv(u, u, 1000), 0, 1000); }
  let lift = muldiv(n, g, 2000);           // the face rises half the depth up-against the extrusion
  let i = 0;
  while (i < n) {
    let k = n - i;                         // 1 = nearest
    let d = muldiv(k, g, 1000) - lift;
    cs[i].x = cx[i] + dx * d;
    cs[i].y = cy[i] + dy * d;
    cs[i].color = mix(sd, dp, fix(muldiv(k - 1, 255, max(1, n - 1))) / 255);
    i++;
  }
  if (hasf) { fc[0].x = fx - dx * lift; fc[0].y = fy - dy * lift; }
}

/** side: colour of the slab next to the face; deep: at the far end; dir: way the slab goes; period: ms of one cycle. */
export function extrudegrow_setup(side: color, deep: color, dir: int, period: time) {
  sd = side;
  dp = deep;
  let d = clamp(dir, 0, 3);
  dx = (d == 0 || d == 2) ? 1 : 0 - 1;
  dy = d < 2 ? 1 : 0 - 1;
  per = clamp(int(period), 2500, 16000);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function extrudegrow_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
