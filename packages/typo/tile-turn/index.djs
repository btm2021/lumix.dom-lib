// typo/tile-turn 0.1.0: letters turn on a vertical axis one after another (live clip from both sides), darken edge-on,
// open on their back colour; later turn back. Contract: tileturn_add(e) per letter (<= 32), tileturn_setup(...), tileturn_step(dt).

let es: el[32];
let ww: int[32];
let n = 0;
let cf: color = #ffffff;
let cb: color = #ff3a6a;
let per = 6000;
let tn = 420;
let t = 0;

export function tileturn_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  ww[n] = e.w;
  n++;
}

function paint() {
  let half = per / 2;
  let lead = 400;
  let sg = (half - lead - tn - 1200) / max(1, n);
  sg = clamp(sg, 30, 90);
  let i = 0;
  while (i < n) {
    let side = 0;                          // 0 front, 1 back
    let k = t - lead - i * sg;             // turning to the back
    if (t >= half) { k = t - half - lead - i * sg; side = 1; }
    let w = ww[i];
    let o = w;                             // open width
    let c: color = side == 0 ? cf : cb;
    if (k >= 0 && k < tn) {
      let u = muldiv(k, 1000, tn);
      let cs = cos(fix(muldiv(u, 180, 1000)));           // 1 .. -1
      o = max(1, abs(int(cs * w)));
      let showb = u >= 500;
      let face: color = (side == 0) == showb ? cb : cf;
      if (side == 1 && !showb) { face = cb; }
      if (side == 1 && showb) { face = cf; }
      c = mix(face, #000000, fix(255 - muldiv(abs(int(cs * 1000)), 200, 1000)) / 340);
    } else if (k >= tn) {
      c = side == 0 ? cb : cf;
    }
    es[i].clip_x = (w - o) / 2;
    es[i].clip_w = o;
    es[i].color = c;
    i++;
  }
}

/** front, back: the two colours of the tiles; period: ms of a cycle (turn to the back, then back); turn: ms of one turn. */
export function tileturn_setup(front: color, back: color, period: time, turn: time) {
  cf = front;
  cb = back;
  per = clamp(int(period), 2500, 20000);
  tn = clamp(int(turn), 150, 2000);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function tileturn_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
