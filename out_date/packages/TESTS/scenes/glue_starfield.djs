// Scene-side glue for bg/starfield (import has no "as": every canvas package exports setup/step/paint).
import { setup, step, paint } from "bg/starfield";
export function starfield_setup(w: int, h: int, count: int, speed: int, tintv: int) { setup(w, h, count, speed, tintv); }
export function starfield_step(dt: time) { step(dt); }
export function starfield_paint() { paint(); }
