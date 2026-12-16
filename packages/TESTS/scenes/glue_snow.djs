// Scene-side glue for fx/snow (what the baker should generate from a CSS "effect:" declaration). Needed today because
// every canvas package exports the same three names and import has no "as": two of them cannot be imported
// into one script directly. Costs one extra call level per function.
import { setup, step, paint } from "fx/snow";
export function snow_setup(w: int, h: int, count: int, c: color, windv: int) { setup(w, h, count, c, windv); }
export function snow_step(dt: time) { step(dt); }
export function snow_paint() { paint(); }
