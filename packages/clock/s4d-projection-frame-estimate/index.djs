// clock/s4d-projection-frame-estimate · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s4d_projection_frame_estimate_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s4d_projection_frame_estimate_tick();
}

export function s4d_projection_frame_estimate_tick() {
  let raw = clock();
  if (raw == previous) { return; }
  previous = raw;
  if (main == none || aux == none) { return; }
  if (raw < 0) {
    main.text = "--:--:--";
    aux.text = "CHUA CO GIO";
    return;
  }
  let c = clamp(raw,0,86399);
  let elapsed=max(0,c-28800);
  let frames=elapsed*24;
  main.text=pad(frames,6);
  aux.text="24 FPS EST. "+pad(elapsed%60,2)+"S";
}
