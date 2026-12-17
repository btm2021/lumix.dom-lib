// Scene-side glue for border/lights (import has no "as": every canvas package exports setup/step/paint).
import { setup, step, paint } from "border/lights";
export function lights_setup(w: int, h: int, g: int, size: int, gap: int, period: int, reverse: bool) { setup(w, h, g, size, gap, period, reverse); }
export function lights_step(dt: time) { step(dt); }
export function lights_paint() { paint(); }
