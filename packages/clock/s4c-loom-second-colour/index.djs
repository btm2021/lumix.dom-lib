// clock/s4c-loom-second-colour · Dải giây bốn sắc
import { clock, date, weekday } from "sys/util";
let a: el = none;
let d: el = none;
let hold = -2;
let sample = -1;
let roman: str(4) = "";
export function s4c_loom_second_colour_setup(e: el, detail: el) {
  a=e;
  d=detail;
  sample=-1;
  hold=-2;
  s4c_loom_second_colour_tick();
}
export function s4c_loom_second_colour_test_sample(c: int) {
  sample=clamp(c,-1,86399);
  hold=-2;
  s4c_loom_second_colour_tick();
}
export function s4c_loom_second_colour_tick() {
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
  let q=s/15;
  a.text = pad(h,2)+":"+pad(m,2);
  d.text = "DAI "+str(q+1)+" / "+pad(s,2)+"S";
  d.color = q==0?#f5ba74:q==1?#89d4b0:q==2?#83badf:#c39ae6;
}
