// typo/swing-sign 0.1.0: the word tilts like a board hung on two chains (warp cols ramp), damped swings after each gust.
// Contract: swingsign_add(e) (<= 8; text has warp="cols ramp L 0"), swingsign_chains(left, right) optional, setup, step.

let es: el[8];
let n = 0;
let ch: el[2];
let chh: int[2];
let hasc = false;
let gs = 6000;
let tl = 5;
let sw = 1300;
let t = 0;

export function swingsign_add(e: el) {
  if (n >= 8) { return; }
  es[n] = e;
  n++;
}
export function swingsign_chains(l: el, r: el) { ch[0] = l; ch[1] = r; chh[0] = l.h; chh[1] = r.h; hasc = true; }

function paint() {
  let env = 1000 - min(1000, muldiv(t, 1000, sw * 3));
  env = muldiv(env, env, 1000);
  let a = int(sin(fix(muldiv(t, 360, sw) % 360)) * muldiv(tl, env, 1000));
  let i = 0;
  while (i < n) {
    es[i].warp_amp = 0 - a;
    i++;
  }
  if (hasc) {
    ch[0].h = chh[0] - a / 2 - tl / 2;
    ch[1].h = chh[1] + a / 2 - tl / 2;
  }
}

/** gust: ms between gusts; tilt: px the sign's ends rise / drop at the first swing; swing: ms of one swing. */
export function swingsign_setup(gust: time, tilt: int, swing: time) {
  gs = clamp(int(gust), 2000, 30000);
  tl = clamp(tilt, 1, 24);
  sw = clamp(int(swing), 500, 4000);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function swingsign_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= gs) { t = 0; }
  if (t > sw * 3 + 50) { return; }
  paint();
}
