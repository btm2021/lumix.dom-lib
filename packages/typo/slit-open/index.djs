// typo/slit-open 0.1.0: a big word seen through a moving slit (live clip window) with two lit edges; the slit scans,
// opens wide, holds, closes. Contract: slitopen_add(text), slitopen_edges(left, right), slitopen_setup(...), slitopen_step(dt).

let tx: el[1];
let ed: el[2];
let has = 0;
let x0 = 0;
let ww = 1;
let t = 0;
let per = 6000;
let sw = 14;

export function slitopen_add(e: el) { tx[0] = e; x0 = e.x; ww = e.w; has |= 1; }
export function slitopen_edges(l: el, r: el) { ed[0] = l; ed[1] = r; has |= 2; }

function smooth(u: int): int {
  let v = clamp(u, 0, 1000);
  return muldiv(muldiv(v, v, 1000), 3000 - 2 * v, 1000);
}

function paint() {
  if ((has & 1) == 0) { return; }
  let scan = per * 40 / 100;            // scanning: there and back
  let open = 500;
  let hold = per * 35 / 100;
  let close = per - scan - open - hold;
  let a = 0;                            // window [a, b) in the box
  let b = 0;
  let lit = 255;
  let mid = ww / 2;
  if (t < scan) {
    let u = muldiv(t, 2000, scan);      // 0..2000: left to right, right to centre
    let c = 0;
    let lo = ww * 18 / 100;              // the word sits in the middle of its box: scan its middle part
    let hi = ww - lo;
    if (u < 1000) { c = lo + muldiv(hi - lo, smooth(u), 1000); }
    else { c = hi - muldiv(hi - mid, smooth(u - 1000), 1000); }
    a = c - sw / 2;
    b = a + sw;
  } else if (t < scan + open) {
    let g = smooth(muldiv(t - scan, 1000, open));
    a = mid - sw / 2 - muldiv(mid - sw / 2, g, 1000);
    b = mid + sw / 2 + muldiv(ww - mid - sw / 2, g, 1000);
    lit = 255 - muldiv(255, g, 1000);
  } else if (t < scan + open + hold) {
    a = 0;
    b = ww;
    lit = 0;
  } else {
    let g = smooth(muldiv(t - scan - open - hold, 1000, close));
    a = muldiv(mid - sw / 2, g, 1000);
    b = ww - muldiv(ww - mid - sw / 2, g, 1000);
    lit = muldiv(255, g, 1000);
  }
  tx[0].clip_x = a;
  tx[0].clip_w = b - a;
  if ((has & 2) != 0) {
    ed[0].x = x0 + a - 1;
    ed[1].x = x0 + b;
    ed[0].alpha = lit;
    ed[1].alpha = lit;
  }
}

/** period: ms of one cycle; slit: width of the slit (px). */
export function slitopen_setup(period: time, slit: int) {
  per = clamp(int(period), 3000, 16000);
  sw = clamp(slit, 4, 64);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function slitopen_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
