// typo/flap-board 0.1.0: Character tiles exchange two preprinted captions with a staggered split-flap motion.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 8100;

export function flapboard_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let cursor = muldiv(t, 2048, period);
  let flip = cursor / 1024;
  let local = cursor % 1024;
  let pairs = max(1, n / 2);
  let i = 0;
  while (i < n) {
    let k = clamp((local - 485 - (i / 2) * 340 / pairs) * 2, 0, 256);
    let incoming = i % 2 != flip;
    let visiblePart = incoming ? k : 256 - k;
    letters[i].alpha = max(0, 2 * visiblePart - 257);
    letters[i].y = by[i] + (incoming ? 1 : -1) * (256 - visiblePart) / 21;
    i++;
  }
}

export function flapboard_setup(periodIn: time) {
  period = clamp(int(periodIn), 5200, 16000);
  t = 0;

  paint();
}

export function flapboard_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
