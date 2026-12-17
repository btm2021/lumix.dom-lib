// clock/s4c-felt-rotation-ten · Đồng hồ khung mười phút
import { clock, date, weekday } from "sys/util";
let a: el = none;
let d: el = none;
let hold = -2;
let sample = -1;
let roman: str(4) = "";
export function s4c_felt_rotation_ten_setup(e: el, detail: el) {
  a=e;
  d=detail;
  sample=-1;
  hold=-2;
  s4c_felt_rotation_ten_tick();
}
export function s4c_felt_rotation_ten_test_sample(c: int) {
  sample=clamp(c,-1,86399);
  hold=-2;
  s4c_felt_rotation_ten_tick();
}
export function s4c_felt_rotation_ten_tick() {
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
  let left=600-c%600;
  a.text = pad(h,2)+":"+pad(m,2);
  d.text = "#" + str(m/10+1) + " " + pad(left/60,2) + "P " + pad(left%60,2) + "S";
}
