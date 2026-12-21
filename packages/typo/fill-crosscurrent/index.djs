// typo/fill-crosscurrent 0.1.0: two filled copies of a word, the top one translucent, their fills stream in opposite
// directions (moire). Contract: fillcrosscurrent_add(bottom), fillcrosscurrent_add(top), setup(speed, mix, tile), step(dt).

let lo: el[1];
let up: el[1];
let has = 0;
let p = 0;          // 1/1000 px
let v = 14;
let al = 120;
let tl = 24;

export function fillcrosscurrent_add(e: el) {
  if ((has & 1) == 0) { lo[0] = e; has |= 1; } else if ((has & 2) == 0) { up[0] = e; has |= 2; }
}

function paint() {
  let q = p / 1000;
  if ((has & 1) != 0) { lo[0].fill_x = q; }
  if ((has & 2) != 0) {
    up[0].fill_x = 0 - q;
    up[0].fill_y = q / 2;
    up[0].alpha = al;
  }
}

/** speed: px per second of each layer; mix: opacity of the top copy 30..220; tile: size of the (square) fill pictures. */
export function fillcrosscurrent_setup(speed: int, opacity: int, tile: int) {
  v = clamp(speed, 1, 80);
  al = clamp(opacity, 30, 220);
  tl = clamp(tile, 1, 512);
  p = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillcrosscurrent_step(dt: time) {
  p = (p + v * clamp(int(dt), 0, 100)) % (tl * 2000);
  paint();
}
