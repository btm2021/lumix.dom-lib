// typo/fill-slot 0.1.0: colour bands of the fill (stacked vertically) spin through the letters like a slot reel, ease
// out onto the next band, rest. Contract: fillslot_add(e) (<= 32), fillslot_setup(band, bands, spin, rest), fillslot_step(dt).

let es: el[32];
let n = 0;
let bh = 40;
let nb = 6;
let sp = 1400;
let rs = 1800;
let k = 0;           // band shown at rest
let t = 0;

export function fillslot_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let y = k * bh;
  if (t < sp) {
    let u = muldiv(t, 1000, sp);
    let q = 1000 - u;                      // ease out cubic over one turn + one band
    let e3 = 1000 - muldiv(muldiv(q, q, 1000), q, 1000);
    y = k * bh + muldiv(bh * (nb + 1), e3, 1000);
  } else { y = (k + 1) * bh; }
  y = y % (bh * nb);
  let i = 0;
  while (i < n) {
    es[i].fill_y = y;
    i++;
  }
}

/** band: px of one colour band; bands: how many; spin: ms of a spin; rest: ms at rest on a colour. */
export function fillslot_setup(band: int, bands: int, spin: time, rest: time) {
  bh = clamp(band, 4, 512);
  nb = clamp(bands, 2, 32);
  sp = clamp(int(spin), 400, 6000);
  rs = clamp(int(rest), 300, 20000);
  k = 0;
  t = sp;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillslot_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= sp + rs) { t = 0; k = (k + 1) % nb; }
  if (t > sp + 40) { return; }
  paint();
}
