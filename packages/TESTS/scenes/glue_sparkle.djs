// Scene-side glue for fx/sparkle (what the baker should generate from a CSS "effect:" declaration). Needed today because
// every canvas package exports the same three names and import has no "as": two of them cannot be imported
// into one script directly. Costs one extra call level per function.
import { setup, step, paint } from "fx/sparkle";
export function sparkle_setup(w: int, h: int, count: int, c: color, ms: int) { setup(w, h, count, c, ms); }
export function sparkle_step(dt: time) { step(dt); }
export function sparkle_paint() { paint(); }
