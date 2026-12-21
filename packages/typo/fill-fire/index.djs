// typo/fill-fire 0.1.0: a flame fill rises inside the letters, their rows quiver (warp rows), short flares.
// Contract: fillfire_add(e) (<= 16; the text has fill= and warp="rows sine L A"), fillfire_setup(rise, haze, tile_h), fillfire_step(dt).

let es: el[16];
let n = 0;
let py = 0;          // 1/1000 px
let ph = 0;
let t = 0;
let rs = 40;
let hz = 1;
let th = 64;
let flare = 0;

export function fillfire_add(e: el) {
  if (n >= 16) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let amp = hz;
  if (flare > 0) { amp = hz + 1; }
  let i = 0;
  while (i < n) {
    es[i].fill_y = py / 1000;
    es[i].warp_phase = ph;
    es[i].warp_amp = amp;
    i++;
  }
}

/** rise: px per second the flames climb; haze: px the rows quiver; tile_h: height of the flame picture (seamless wrap). */
export function fillfire_setup(rise: int, haze: int, tile_h: int) {
  rs = clamp(rise, 5, 150);
  hz = clamp(haze, 0, 3);
  th = clamp(tile_h, 1, 4096);
  py = 0;
  ph = 0;
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillfire_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t += d;
  py = (py + rs * d) % (th * 1000);
  ph = (ph + d * 3 / 4) % 256;
  if (flare > 0) { flare -= d; }
  if (t >= 1700) { t = 0; if (rand(3) == 0) { flare = 260; } }
  paint();
}
