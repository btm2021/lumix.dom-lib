// typo/flag-wave 0.1.0: columns ripple in a travelling wave (warp cols sine) with a light / shadow fill of the same
// wavelength locked to the wave. Contract: flagwave_add(e) (<= 8), flagwave_setup(period, len, amp), flagwave_step(dt).

let es: el[8];
let n = 0;
let per = 1800;
let ln = 64;
let am = 3;
let t = 0;

export function flagwave_add(e: el) {
  if (n >= 8) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let ph = muldiv(t, 256, per);                 // wave phase, 256 per cycle, the wave runs to the right
  let i = 0;
  while (i < n) {
    es[i].warp_phase = 256 - ph;
    es[i].warp_amp = am;
    es[i].fill_x = ln - muldiv(ph, ln, 256) + ln / 4;
    i++;
  }
}

/** period: ms of one wave; len: wavelength in px (the warp's L and the fill width); amp: px of the ripple. */
export function flagwave_setup(period: time, wave_len: int, amp: int) {
  per = clamp(int(period), 600, 8000);
  ln = clamp(wave_len, 16, 256);
  am = clamp(amp, 1, 8);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function flagwave_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
