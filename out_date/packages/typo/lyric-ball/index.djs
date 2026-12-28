// typo/lyric-ball 0.1.0: A bouncing marker arcs between syllables, touching each word in time and fading during the return.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let base: color = #addaff;
let accent: color = #ffcc55;
let period: int = 4500;
let distance: int = 14;

export function lyricball_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  if (n < 3) { return; }
  let last = n - 2;
  let all = muldiv(t, (n - 1) * 256, period);
  let pos = min(last, all / 256);
  let phase = all % 256;
  let nextIndex = pos < last ? pos + 1 : 0;
  let i = 0;
  while (i < n) {
    if (i == n - 1) {
      letters[i].x = bx[i] + bx[pos] - bx[0] + (bx[nextIndex] - bx[pos]) * phase / 256;
      letters[i].y = by[i] - distance * phase * (256 - phase) / 16384;
      letters[i].alpha = pos == last ? max(0, 255 - min(phase, 256 - phase) * 8) : 255;
    } else {
      letters[i].color = (phase < 128 ? pos : nextIndex) == i ? accent : base;
    }
    i++;
  }
}

export function lyricball_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 3000, 16000);
  distance = clamp(distanceIn, 4, 22);
  t = 0;

  paint();
}

export function lyricball_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
