// typo/quet-nuoc-lo-chu 0.1.0: wipe-reveals text by widening its clip window from the left (ease-out), then holds.
// Contract: quetnuoclochu_add(e) per text element (max 8), quetnuoclochu_setup(period, dur, width) once from init(),
// quetnuoclochu_step(dt) from update(). The cycle restarts at 0 with the window closed (hard reset).
let es: el[8];
let n = 0;
let per = 7200;
let dur = 1800;
let full = 184;
let t = 0;

export function quetnuoclochu_add(e: el) {
  if (n >= 8) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let q = clamp(t * 256 / dur, 0, 256);
  let r = 256 - q;
  let e2 = 256 - (r * r >> 8);
  let w = full * e2 / 256;
  let i = 0;
  while (i < n) {
    es[i].clip_x = 0;
    es[i].clip_w = w;
    i++;
  }
}

/** period: loop length (ms, 2200..14000); dur: wipe time (ms, 300..6000); width: full reveal width (px, 8..192). */
export function quetnuoclochu_setup(period: time, dur_ms: time, width: int) {
  per = clamp(int(period), 2200, 14000);
  dur = clamp(int(dur_ms), 300, 6000);
  full = clamp(width, 8, 192);
  t = 0;
  paint();
}

/** Advances by dt (ms) and moves the wipe. Call from update(). */
export function quetnuoclochu_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % per;
  paint();
}
