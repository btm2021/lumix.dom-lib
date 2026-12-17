// clock/s4c-warp-gray-seconds · Giây mã Gray
import { clock, date, weekday } from "sys/util";
let a: el = none;
let d: el = none;
let hold = -2;
let sample = -1;
let roman: str(4) = "";
export function s4c_warp_gray_seconds_setup(e: el, detail: el) {
  a=e;
  d=detail;
  sample=-1;
  hold=-2;
  s4c_warp_gray_seconds_tick();
}
export function s4c_warp_gray_seconds_test_sample(c: int) {
  sample=clamp(c,-1,86399);
  hold=-2;
  s4c_warp_gray_seconds_tick();
}
export function s4c_warp_gray_seconds_tick() {
  if (a==none || d==none) { return; }
  let c=sample>=0?sample:clock();
  if (hold==c) { return; }
  hold=c;
  if (c<0) {
    a.text="--:--"; d.text="CHUA CO GIO"; return;
  }
  c=c%86400;
  let h=c/3600;
  let m=c/60%60;
  let s=c%60;
  let r = s ^ (s >> 1);
  a.text = pad(h,2) + ":" + pad(m,2);
  d.text = str(r/32)+str(r/16%2)+str(r/8%2) + " " + str(r/4%2)+str(r/2%2)+str(r%2);
}
