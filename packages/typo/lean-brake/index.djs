// typo/lean-brake 0.1.0: the word runs in leaning forward (warp rows ramp), brakes with an overshooting lean, settles,
// then leans back and dashes off. Contract: leanbrake_add(e) (<= 8; text has warp="rows ramp L 0"), setup, step.

let es: el[8];
let bx: int[8];
let n = 0;
let ww = 192;
let per = 5200;
let ln = 8;
let t = 0;

export function leanbrake_add(e: el) {
  if (n >= 8) { return; }
  es[n] = e;
  bx[n] = e.x;
  ww = max(ww, e.w);
  n++;
}

function paint() {
  let run = 420;
  let off = 0;
  let lean = 0;                       // + = top ahead to the left (running left)
  if (t < run) {
    let u = muldiv(t, 1000, run);
    off = muldiv(ww, muldiv(1000 - u, 1000 - u, 1000), 1000);   // decelerating to the stop
    lean = ln;
  } else {
    let k = t - run;
    let env = 1000 - min(1000, muldiv(k, 1000, 1100));
    lean = int(cos(fix(min(k * 360 / 380, 360 * 6))) * muldiv(ln, env, 1000));   // swings past and back
    lean = 0 - lean;
    let tgo = per - 700;
    if (t >= tgo) {
      let v = t - tgo;
      if (v < 300) { lean = 0 - muldiv(ln / 2, v, 300); }                       // leans back to take off
      else { let u = muldiv(v - 300, 1000, 400); lean = ln; off = 0 - muldiv(ww, muldiv(u, u, 1000), 1000); }
    }
  }
  let i = 0;
  while (i < n) {
    es[i].x = bx[i] + off;
    es[i].warp_amp = 0 - lean;
    i++;
  }
}

/** period: ms of one cycle; lean: px the top of the word leans while running. */
export function leanbrake_setup(period: time, lean: int) {
  per = clamp(int(period), 2500, 16000);
  ln = clamp(lean, 1, 20);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function leanbrake_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
