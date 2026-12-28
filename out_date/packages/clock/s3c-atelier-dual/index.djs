// clock/s3c-atelier-dual · Đồng hồ hai địa danh
import { clock } from "sys/clock";
let t: el = none;
let subline: el = none;
let sample = -1;
let last = -2;
let offset = 180;

export function s3c_atelier_dual_setup(main: el, detail: el, offsetIn: int) {
  t = main;
  subline = detail;
  offset = clamp(offsetIn, -720, 840);
  sample = -1;
  last = -2;
  s3c_atelier_dual_tick();
}

// -1 returns to the device source. Other values inject seconds of the local day for tests.
export function s3c_atelier_dual_set_sample(c: int) {
  sample = clamp(c, -1, 86399);
  last = -2;
  s3c_atelier_dual_tick();
}

export function s3c_atelier_dual_tick() {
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
  let q = (c + offset * 60 + 86400) % 86400;
  t.text = pad(h,2) + ":" + pad(m,2);
  subline.text = "GIO PHU " + pad(q / 3600,2) + ":" + pad(q / 60 % 60,2) + ":" + pad(q % 60,2);
}
