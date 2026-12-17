// clock/s3c-brass-12h · Đồng hồ đồng 12 giờ
import { clock } from "sys/clock";
let t: el = none;
let subline: el = none;
let sample = -1;
let last = -2;
let offset = 0;

export function s3c_brass_12h_setup(main: el, detail: el) {
  t = main;
  subline = detail;
  sample = -1;
  last = -2;
  s3c_brass_12h_tick();
}

// -1 returns to the device source. Other values inject seconds of the local day for tests.
export function s3c_brass_12h_set_sample(c: int) {
  sample = clamp(c, -1, 86399);
  last = -2;
  s3c_brass_12h_tick();
}

export function s3c_brass_12h_tick() {
  if (t == none || subline == none) { return; }
  let c = sample >= 0 ? sample : clock();
  if (c == last) { return; }
  last = c;
  if (c < 0) {
    t.text = "--:--";
    subline.text = "CHUA CO GIO";
    return;
  }
  c = c % 86400;
  let h = c / 3600;
  let m = c / 60 % 60;
  let s = c % 60;
  let hour12 = h % 12;
  if (hour12 == 0) { hour12 = 12; }
  t.text = pad(hour12,2) + ":" + pad(m,2);
  subline.text = (h < 12 ? "AM  /  " : "PM  /  ") + pad(s,2) + "S";
}
