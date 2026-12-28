// lumix/slide 2.0.0 (PENDING, does not bake today): the program-based slide show. Each slide is a <program>;
// the transition is the program's enter/exit tracks (index.dcss of this folder: slide-in-* / slide-out-*
// utilities); the timing is `dur` on the program or slide_hold(); this module only adds what programs do not
// give by themselves: auto-advance with per-slide holds that the app can change, pause, next/prev/goto, and the
// position indicator.
// Waits for (lumix.DOMScript docs/10): go(id) and scene.program / scene.program_ms (section 4, 6.4); a program
// id usable as a value (enum generated from the ids) so a module can take `p: Prog`; on("enter:..") reachable
// from a package (events in modules, or the scene forwarding them: slide_enter(k) below is that forwarding);
// a scene with a <script> and more than one <program> (prepare.py today: "scene có script chỉ được một
// <program>"); el[] parameters for the indicator (all(".dot") passed in).

const MAXS = 8;

let n = 0;               // slides (programs) in order
let hold: int[8];        // ms per slide; 0 = the program's own dur
let cur = 0;
let tm = 0;
let paused = false;
let dots: el[8];
let nd = 0;

/** Declares the show: count programs in document order, default hold per slide (0 = each program's dur). */
export function slide_setup(count: int, holdms: time) {
  n = clamp(count, 1, MAXS);
  let i = 0;
  while (i < MAXS) { hold[i] = int(holdms); i++; }
}

/** Hold time of slide k (overrides the program's dur; the app can call it through a param handler). */
export function slide_hold(k: int, ms: time) { if (k >= 0 && k < MAXS) { hold[k] = int(ms); } }

/** Indicator element for slide k. */
export function slide_dot(e: el, k: int) {
  if (k < 0 || k >= MAXS) { return; }
  dots[k] = e;
  nd = max(nd, k + 1);
}

/** The scene forwards on("enter:<program>") here with the slide number: resets the hold clock, moves the dot. */
export function slide_enter(k: int) {
  cur = k;
  tm = 0;
  let i = 0;
  while (i < nd) { dots[i].alpha = i == cur ? 255 : 60; i++; }
}

/** Next slide: go() to its program (takes effect at the start of the next frame). */
export function slide_next() { go_k((cur + 1) % n); }

/** Previous slide (wraps). */
export function slide_prev() { go_k((cur + n - 1) % n); }

/** Slide k. */
export function slide_goto(k: int) { if (k >= 0 && k < n) { go_k(k); } }

/** Stops (true) or resumes (false) the hold-based auto-advance. */
export function slide_pause(p: bool) { paused = p; }

/** Auto-advance by hold when set (a program with dur and next="auto" advances by itself). */
export function slide_step(dt: time) {
  if (paused || hold[cur] == 0) { return; }
  tm += int(dt);
  if (tm >= hold[cur]) { slide_next(); }
}

// WAITS FOR: go() taking a program by number (or a Prog enum value from the scene). Neither exists.
function go_k(k: int) {
  go(k);
}
