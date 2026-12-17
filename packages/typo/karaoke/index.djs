// typo/karaoke 0.1.0: Progressive lyric coloring retains sung syllables, holds the last note and resets the entire line softly.

let letters: el[24];
let n = 0;
let t = 0;
let base: color = #8eacfd;
let accent: color = #ffdf42;
let period: int = 6600;

export function karaoke_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let pos = muldiv(t, 1024, period);
  let sweep = pos * n * 256 / 768;
  let reset = clamp((1024 - pos) * 2, 0, 256);
  let i = 0;
  while (i < n) {
    let lit = clamp(sweep - i * 256, 0, 256);
    letters[i].color = mix(base, accent, fix(lit * reset / 256) / 256);
    i++;
  }
}

export function karaoke_setup(baseIn: color, accentIn: color, periodIn: time) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 3200, 16000);
  t = 0;

  paint();
}

export function karaoke_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
