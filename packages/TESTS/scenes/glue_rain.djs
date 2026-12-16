// Scene-side glue for fx/rain (what the baker should generate from a CSS "effect:" declaration). Needed today because
// every canvas package exports the same three names and import has no "as": two of them cannot be imported
// into one script directly. Costs one extra call level per function.
import { setup, step, paint } from "fx/rain";
export function rain_setup(w: int, h: int, count: int, c: color, speed: int) { setup(w, h, count, c, speed); }
export function rain_step(dt: time) { step(dt); }
export function rain_paint() { paint(); }
