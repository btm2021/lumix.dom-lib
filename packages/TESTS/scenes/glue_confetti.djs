// Scene-side glue for fx/confetti (what the baker should generate from a CSS "effect:" declaration). Needed today because
// every canvas package exports the same three names and import has no "as": two of them cannot be imported
// into one script directly. Costs one extra call level per function.
import { setup, step, paint } from "fx/confetti";
export function confetti_setup(w: int, h: int, count: int, speed: int) { setup(w, h, count, speed); }
export function confetti_step(dt: time) { step(dt); }
export function confetti_paint() { paint(); }
