// typo/book-fold 0.1.0: A hinged book fold compresses both sides toward the spine, then opens back to the full title.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 6300;
let distance: int = 9;

export function bookfold_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = muldiv(t, 1000, period);
  let fold = max(0, 255 - abs(q - 500));
  let xmid = (bx[0] + bx[n - 1]) / 2;
  let i = 0;
  while (i < n) {
    let edge = abs(2 * i + 1 - n);
    letters[i].x = bx[i] + (xmid - bx[i]) * fold / 255;
    letters[i].y = by[i] - distance * edge * fold / (n * 255);
    letters[i].alpha = max(0, 255 - fold * (5 + edge) / 4);
    i++;
  }
}

export function bookfold_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 4200, 16000);
  distance = clamp(distanceIn, 2, 12);
  t = 0;

  paint();
}

export function bookfold_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
