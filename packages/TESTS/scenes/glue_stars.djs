// Scene-side glue for bg/stars (what the baker should generate from a CSS "effect:" declaration). Needed today because
// every canvas package exports the same three names and import has no "as": two of them cannot be imported
// into one script directly. Costs one extra call level per function.
import { setup, step, paint } from "bg/stars";
export function stars_setup(w: int, h: int, count: int, tint: int, sky: int, speedv: int) { setup(w, h, count, tint, sky, speedv); }
export function stars_step(dt: time) { step(dt); }
export function stars_paint() { paint(); }
