// typo/zoom-fly 0.1.0: copies of a word at growing font sizes, one shown at a time: it flies in from far away, bounces
// on the rest size, holds, recedes. Contract: zoomfly_add(e) small to large (the last = overshoot, <= 10), setup, step.

let es: el[10];
let n = 0;
let per = 5000;
let fl = 700;
let t = 0;

export function zoomfly_add(e: el) {
  if (n >= 10) { return; }
  es[n] = e;
  e.alpha = 0;
  n++;
}

function show(k: int, a: int) {
  let i = 0;
  while (i < n) {
    es[i].alpha = i == k ? a : 0;
    i++;
  }
}

function paint() {
  if (n < 2) { return; }
  let rest = n - 2;
  let back = 500;
  if (t < fl) {
    let u = muldiv(t, 1000, fl);
    let k = muldiv(u * u / 1000, n, 1000);          // accelerating towards the viewer
    k = min(k, n - 1);
    show(k, 70 + muldiv(185, k + 1, n));
  } else if (t < fl + 90) {
    show(n - 1, 255);                               // overshoot
  } else if (t < per - back) {
    show(rest, 255);
  } else {
    let u = muldiv(t - (per - back), 1000, back);
    let k = rest - muldiv(rest + 1, u, 1000);
    if (k < 0) { show(0, 0); } else { show(k, 255 - muldiv(200, u, 1000)); }
  }
}

/** period: ms of one cycle; fly: ms of the flight in. */
export function zoomfly_setup(period: time, fly: time) {
  per = clamp(int(period), 2500, 16000);
  fl = clamp(int(fly), 200, min(3000, per / 2));
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function zoomfly_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
