// clock/s4c-chambray-day-bands · Đồng hồ bốn dải ngày
import { clock, date, weekday } from "sys/util";
let a: el = none;
let d: el = none;
let hold = -2;
let sample = -1;
let roman: str(4) = "";
export function s4c_chambray_day_bands_setup(e: el, detail: el) {
  a=e;
  d=detail;
  sample=-1;
  hold=-2;
  s4c_chambray_day_bands_tick();
}
export function s4c_chambray_day_bands_test_sample(c: int) {
  sample=clamp(c,-1,86399);
  hold=-2;
  s4c_chambray_day_bands_tick();
}
export function s4c_chambray_day_bands_tick() {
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
  let n=h/6;
  a.text = pad(h,2)+":"+pad(m,2)+":"+pad(s,2);
  d.text = n==0?"DEM 00-05":n==1?"SANG 06-11":n==2?"TRUA 12-17":"TOI 18-23";
}
