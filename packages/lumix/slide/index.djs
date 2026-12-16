// lumix/slide 2.0.0: slide shows for the card. The module keeps the show (which slide, transition progress, holds,
// auto-advance, beat) and gives NUMBERS per slide; the scene writes them into its elements from update():
//   rect / img (the card moves these):  e.x = X + slide_x(k);  e.y = Y + slide_y(k)   (travel in 4 directions)
//   text (the card cannot move a text element; alpha only):  t.alpha = slide_a(k)       (crossfade)
//   position dots:  d.alpha = slide_dot_a(k)
//   parallax:  layer.x = X + slide_par(k, 50)  (this layer travels 50 % of the slide's way: a slower, farther layer)
//              sky.x = X + slide_drift(25, 192)  (a layer drifting all the time, wrapped every 192 px)
//   carousel:  e.x = X + slide_car(k)  (every slide beside the next one; the strip moves one slide per change, wraps)
//   ken burns (pan only): img.x = X + slide_kb(k, 40)  (a wide picture slides 40 px left during slide k's hold;
//              zoom needs frames baked by the compiler, which a library cannot do)
//   beat:  slide_bpm(120, 4) holds every slide 4 beats at 120 BPM; slide_beat() = 255 on each beat, fading to 0.
// 2.0.0: runs on the card (script VM): 1.0.0 took element handles (slide_add(e, k)), which the card cannot run.
// Up to 8 slides. Ease: smoothstep (local; moves to lumix/ease when that package exists).

const MAXS = 8;

/** Direction the slides travel: left = the next slide comes in from the right edge. */
export enum Dir { left, right, up, down }

let W = 192;
let H = 64;
let dir: Dir = Dir.left;
let mv = 400;            // transition, ms
let hold: int[8];        // ms per slide
let ns = 1;
let cur = 0;
let prev = -1;           // slide leaving (-1: none)
let fwd = true;          // travel of the running transition
let tm = 0;              // ms on the current slide
let moving = 0;          // ms left of the transition
let paused = false;
let clock = 0;           // ms since setup (drift), wrapped
let bms = 0;             // beat length, ms (0: no beat)
let bt = 0;              // ms since the last beat

// smoothstep on 0..256
function ease(q: int): int {
  return q * q * (768 - 2 * q) >> 16;
}

// eased progress of the running transition, 0..256 (256: no transition)
function prog(): int {
  if (moving <= 0) { return 256; }
  let q = (mv - moving) * 256 / mv;
  return ease(q);
}

// offset in panel units * 256 of slide k: 0 shown, +-256 one panel away (the side it comes from / leaves to)
function off(k: int): int {
  let e = prog();
  let s = fwd ? 256 : -256;
  let es = e * s / 256;
  if (k == cur) { return moving > 0 ? s - es : 0; }
  if (k == prev && moving > 0) { return 0 - es; }
  return 512;
}

/**
 * Sets up the show: n slides (1..8), w, h = panel (or slide area) size in px; d = travel direction (Dir.left: next
 * slide enters from the right); holdms = default time on each slide; movems = transition time (100..5000).
 */
export function slide_setup(n: int, w: int, h: int, d: Dir, holdms: time, movems: time) {
  ns = clamp(n, 1, MAXS);
  W = max(1, w);
  H = max(1, h);
  dir = d;
  mv = clamp(int(movems), 100, 5000);
  let i = 0;
  while (i < MAXS) { hold[i] = max(int(holdms), mv); i++; }
}

/** Time on slide k (at least the transition time). */
export function slide_hold(k: int, ms: time) {
  if (k >= 0 && k < MAXS) { hold[k] = max(int(ms), mv); }
}

/** Beat: every slide holds `beats` beats at bpm (30..300); slide_beat() pulses on each beat. */
export function slide_bpm(bpm: int, beats: int) {
  bms = 60000 / clamp(bpm, 30, 300);
  bt = 0;
  let i = 0;
  while (i < MAXS) { hold[i] = max(bms * clamp(beats, 1, 64), mv); i++; }
}

// change to slide k; f: the travel direction of dir (false: the opposite, for prev)
function change(k: int, f: bool) {
  if (k == cur) { return; }
  prev = cur;
  cur = k;
  fwd = f;
  tm = 0;
  moving = mv;
}

/** Next slide (wraps), travelling in the set direction. */
export function slide_next() { change((cur + 1) % ns, true); }

/** Previous slide (wraps), travelling the other way. */
export function slide_prev() { change((cur + ns - 1) % ns, false); }

/** Goes to slide k (forward travel when k is after the current slide). */
export function slide_goto(k: int) {
  if (k >= 0 && k < ns) { change(k, k > cur); }
}

/** Stops (true) or resumes (false) the auto-advance; a running transition finishes. */
export function slide_pause(p: bool) { paused = p; }

/** The slide shown now (the one coming in during a transition). */
export function slide_current(): int { return cur; }

/** Advances the clocks by dt (ms): transitions, auto-advance, beat. Call from update() before reading the numbers. */
export function slide_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  clock = (clock + d) & 0xFFFFFF;
  if (bms > 0) { bt = (bt + d) % bms; }
  if (moving > 0) {
    moving = max(0, moving - d);
    if (moving == 0) { prev = -1; }
  }
  if (paused || ns < 2) { return; }
  tm += d;
  if (tm >= hold[cur]) { slide_next(); }
}

/** x offset of slide k's content (rect / img): 0 when shown, one panel left or right when not (dir left / right). */
export function slide_x(k: int): int {
  let o = off(k);
  if (o == 512) { return W; }
  if (dir == Dir.up || dir == Dir.down) { return 0; }
  let x = o * W / 256;
  return dir == Dir.left ? x : 0 - x;
}

/** y offset of slide k's content (rect / img): dir up / down; 0 for left / right (they travel in x). */
export function slide_y(k: int): int {
  if (dir == Dir.left || dir == Dir.right) { return 0; }
  let o = off(k);
  if (o == 512) { return H; }
  let y = o * H / 256;
  return dir == Dir.up ? y : 0 - y;
}

/** alpha of slide k for a crossfade (text elements): 255 shown, 0 hidden, in between during a transition. */
export function slide_a(k: int): int {
  let e = prog();
  let a = e * 255 / 256;
  if (k == cur) { return moving > 0 ? a : 255; }
  if (k == prev && moving > 0) { return 255 - a; }
  return 0;
}

/** Parallax: slide k's offset scaled to pct % (0..200) of its travel (a layer that moves less looks farther). */
export function slide_par(k: int, pct: int): int {
  let x = slide_x(k);
  if (x == W) { return W; }
  return x * clamp(pct, 0, 200) / 100;
}

/** A layer drifting left all the time at pct % of 32 px/s, wrapped every `wrap` px (draw it twice, wrap apart). */
export function slide_drift(pct: int, wrap: int): int {
  let w = max(1, wrap);
  let d = clock * 32 / 1000 * clamp(pct, 0, 400) / 100;
  return 0 - d % w;
}

/** Carousel: x offset of slide k when all slides sit side by side (k * w) and the strip turns one slide per change. */
export function slide_car(k: int): int {
  let e = prog();
  let pos = cur * 256;                                       // strip position, slides * 256
  if (moving > 0 && prev >= 0) { pos = prev * 256 + (fwd ? e : 0 - e); }
  let m = ns * 256;
  let r0 = (k * 256 - pos) % m;
  let rel = (r0 + m) % m;
  if (rel > m / 2) { rel -= m; }                             // the nearer way round
  return rel * W / 256;
}

/** Ken Burns pan: x offset (0 .. -range px) of slide k's picture across its hold (0 when not shown). */
export function slide_kb(k: int, range: int): int {
  if (k != cur) { return 0; }
  let h = max(1, hold[cur]);
  return 0 - min(tm, h) * range / h;
}

/** Position dot of slide k: alpha 255 for the current slide, 60 for the others. */
export function slide_dot_a(k: int): int { return k == cur ? 255 : 60; }

/** Beat pulse: 255 at each beat, fading to 0 over the beat (0 without slide_bpm). */
export function slide_beat(): int {
  if (bms <= 0) { return 0; }
  return 255 - bt * 255 / bms;
}
