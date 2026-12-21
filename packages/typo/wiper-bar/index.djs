// typo/wiper-bar 0.1.0: a bar sweeps across; the text exists only behind it (live clip), then a second sweep wipes it.
// Contract: wiperbar_add(text), wiperbar_bar(rect), wiperbar_glow(rect, optional), wiperbar_setup(...), wiperbar_step(dt).

let tx: el[1];
let br: el[1];
let gl: el[1];
let has = 0;
let x0 = 0;
let ww = 1;
let bw = 3;
let bx0 = 0;
let gw = 10;
let gx0 = 0;
let t = 0;
let per = 5200;
let sw = 900;

export function wiperbar_add(e: el) { tx[0] = e; x0 = e.x; ww = e.w; has |= 1; }
export function wiperbar_bar(e: el) { br[0] = e; bx0 = e.x; bw = e.w; has |= 2; }
export function wiperbar_glow(e: el) { gl[0] = e; gx0 = e.x; gw = e.w; has |= 4; }

function ease(u: int): int {             // 0..1000, ease in-out
  let v = clamp(u, 0, 1000);
  return muldiv(muldiv(v, v, 1000), 3000 - 2 * v, 1000);
}

function paint() {
  if ((has & 3) != 3) { return; }
  let p = 0 - 1;                         // bar position over the text box, px from its left edge; -1 = parked
  let wipe = false;
  let t2 = per - sw - 500;
  if (t < sw) { p = muldiv(ww + bw, ease(muldiv(t, 1000, sw)), 1000) - bw; }
  else if (t >= t2 && t < t2 + sw) { p = muldiv(ww + bw, ease(muldiv(t - t2, 1000, sw)), 1000) - bw; wipe = true; }
  if (p < 0 - bw) { p = 0 - bw; }
  let show = t >= sw && t < t2;
  if (p >= 0 - bw && (t < sw || wipe)) {
    if (wipe) { tx[0].clip_x = max(0, p + bw); tx[0].clip_w = ww; }
    else { tx[0].clip_x = 0; tx[0].clip_w = max(0, p); }
    br[0].x = x0 + p;
    br[0].alpha = (p >= 0 && p < ww - bw) ? 255 : 0;
  } else {
    tx[0].clip_x = 0;
    tx[0].clip_w = show ? ww : 0;
    br[0].alpha = 0;
  }
  if ((has & 4) != 0) {
    gl[0].x = x0 + p + bw / 2 - gw / 2;
    gl[0].alpha = ((t < sw || wipe) && p > 0 && p < ww - bw) ? 150 : 0;
  }
}

/** period: ms of one cycle; sweep: ms of one pass of the bar. */
export function wiperbar_setup(period: time, sweep: time) {
  per = clamp(int(period), 2500, 16000);
  sw = clamp(int(sweep), 300, min(4000, per / 3));
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function wiperbar_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
