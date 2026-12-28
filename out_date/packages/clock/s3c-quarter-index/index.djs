// clock/s3c-quarter-index · Đồng hồ chỉ mục quý giờ
import { clock } from "sys/clock";
let t: el = none;
let subline: el = none;
let sample = -1;
let last = -2;
let offset = 0;

export function s3c_quarter_index_setup(main: el, detail: el) {
  t = main;
  subline = detail;
  sample = -1;
  last = -2;
  s3c_quarter_index_tick();
}

// -1 returns to the device source. Other values inject seconds of the local day for tests.
export function s3c_quarter_index_set_sample(c: int) {
  sample = clamp(c, -1, 86399);
  last = -2;
  s3c_quarter_index_tick();
}

export function s3c_quarter_index_tick() {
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
  t.text = pad(h,2) + ":" + pad(m,2);
  subline.text = "MOC " + str(m / 15 + 1) + "/4  " + pad(s,2) + "S";
}
