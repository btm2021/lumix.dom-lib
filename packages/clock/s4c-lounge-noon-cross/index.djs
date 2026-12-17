// clock/s4c-lounge-noon-cross · Đồng hồ qua trưa
import { clock, date, weekday } from "sys/util";
let a: el = none;
let d: el = none;
let hold = -2;
let sample = -1;
let roman: str(4) = "";
export function s4c_lounge_noon_cross_setup(e: el, detail: el) {
  a=e;
  d=detail;
  sample=-1;
  hold=-2;
  s4c_lounge_noon_cross_tick();
}
export function s4c_lounge_noon_cross_test_sample(c: int) {
  sample=clamp(c,-1,86399);
  hold=-2;
  s4c_lounge_noon_cross_tick();
}
export function s4c_lounge_noon_cross_tick() {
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
  let delta=c-43200;
  let n=abs(delta);
  a.text = pad(h,2)+":"+pad(m,2);
  d.text = (delta<0?"-":"+") + str(n/60) + "P " + pad(n%60,2) + "S";
}
