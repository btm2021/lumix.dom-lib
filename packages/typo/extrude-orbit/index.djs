// typo/extrude-orbit 0.1.0: an extruded slab (N copies behind the face) whose direction turns full circle; the sides
// are lit by a fixed upper-left light. Contract: extrudeorbit_add(e) per copy (far first, <= 12), extrudeorbit_face(e), setup, step.

let cs: el[12];
let cx: int[12];
let cy: int[12];
let n = 0;
let sd: color = #2a80ff;
let sh: color = #06103a;
let per = 8000;
let dpt = 6;
let t = 0;

export function extrudeorbit_add(e: el) {
  if (n >= 12) { return; }
  cs[n] = e; cx[n] = e.x; cy[n] = e.y;
  n++;
}
export function extrudeorbit_face(e: el) { }

function paint() {
  let a = muldiv(t, 360, per);
  let c = cos(fix(a));
  let s = sin(fix(a));
  // light from the upper left: a side pointing that way (a = 225) is lit; the far end of the slab is darker
  let lit = 90 + int((cos(fix((a + 135) % 360)) + 1) * 83);   // 90..255: the side in shadow stays visible
  let used = min(n, dpt);
  let i = 0;
  while (i < n) {
    let k = n - i;                           // 1 = nearest
    let d = min(k, dpt) * dpt / max(1, used);
    if (k > dpt) { d = dpt; }
    cs[i].x = cx[i] + int(c * d);
    cs[i].y = cy[i] + int(s * d);
    let base = mix(sh, sd, fix(clamp(lit, 0, 255)) / 255);
    cs[i].color = mix(base, sh, fix(muldiv(k - 1, 160, max(1, n - 1))) / 255);
    i++;
  }
}

/** side: lit side colour; shade: unlit side colour; period: ms per turn; depth: px of the slab. */
export function extrudeorbit_setup(side: color, shade: color, period: time, depth: int) {
  sd = side;
  sh = shade;
  per = clamp(int(period), 3000, 30000);
  dpt = clamp(depth, 2, 12);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function extrudeorbit_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
