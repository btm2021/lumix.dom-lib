// lumix/i18n 0.1.0: switches the language of a sign on a beat (Việt / English for tourist areas): a rotation of
// languages, each held for a time, with an optional fade out / in. The scene keeps one text per language and shows
// the current one:
//   elements: bind-visible="i18n_is(Lang.en)" bind-alpha="i18n_alpha()"
//   canvas:   text(x, y, i18n_is(Lang.vi) ? "MỞ CỬA" : "OPEN", c)
// Strings stay in the scene: a function cannot return or take a string on the card (.dpv).

/** Languages (the text of each is in the scene; zh, ko, ja need a font that has their letters). */
export enum Lang { vi, en, zh, ko, ja }

let seq: Lang[8];
let ns = 0;
let cur = 0;            // index in seq
let hold = 4000;
let fade = 300;
let tm = 0;
let paused = false;

/** Restarts: each language is held holdms (>= 500), fading out over the last fadems and in over the first (0 = cut). */
export function i18n_setup(holdms: time, fadems: time) {
  hold = max(int(holdms), 500);
  fade = clamp(int(fadems), 0, hold / 2);
  ns = 0;
  cur = 0;
  tm = 0;
}

/** Appends l to the rotation (up to 8). With none added the sign stays in Lang.vi. */
export function i18n_add(l: Lang) {
  if (ns < 8) {
    seq[ns] = l;
    ns++;
  }
}

/** Advances the clock by dt (ms); moves to the next language every hold. Call from update(). */
export function i18n_step(dt: time) {
  if (paused || ns < 2) { return; }
  tm += clamp(int(dt), 0, 1000);
  if (tm >= hold) {
    tm -= hold;
    cur = (cur + 1) % ns;
  }
}

/** The language shown now. */
export function i18n_lang(): Lang { return ns == 0 ? Lang.vi : seq[cur]; }

/** Is l the language shown now? */
export function i18n_is(l: Lang): bool { return i18n_lang() == l; }

/** Opacity 0..255 for the fade: rises over the first fade ms of a language, falls over its last fade ms. */
export function i18n_alpha(): int {
  if (fade == 0 || ns < 2) { return 255; }
  if (tm < fade) { return 255 * tm / fade; }
  if (tm > hold - fade) { return 255 * (hold - tm) / fade; }
  return 255;
}

/** Shows l now (if it is in the rotation) and restarts its hold, fully visible. */
export function i18n_set(l: Lang) {
  let i = 0;
  while (i < ns) {
    if (seq[i] == l) {
      cur = i;
      tm = fade;
    }
    i++;
  }
}

/** Stops (true) or resumes (false) the rotation. */
export function i18n_pause(p: bool) { paused = p; }
