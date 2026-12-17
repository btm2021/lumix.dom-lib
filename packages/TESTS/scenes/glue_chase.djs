// Scene-side glue for border/chase (import has no "as": every canvas package exports setup/step/paint).
import { setup, step, paint } from "border/chase";
export function chase_setup(w: int, h: int, g: int, thick: int, dashv: int, speed: int) { setup(w, h, g, thick, dashv, speed); }
export function chase_step(dt: time) { step(dt); }
export function chase_paint() { paint(); }
