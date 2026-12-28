// clock/s4c-brocade-multiplex · Đồng hồ ba lớp chữ
import { clock, date, weekday } from "sys/util";
let a: el = none;
let d: el = none;
let hold = -2;
let sample = -1;
let roman: str(4) = "";
export function s4c_brocade_multiplex_setup(e: el, detail: el) {
  a=e;
  d=detail;
  sample=-1;
  hold=-2;
  s4c_brocade_multiplex_tick();
}
export function s4c_brocade_multiplex_test_sample(c: int) {
  sample=clamp(c,-1,86399);
  hold=-2;
  s4c_brocade_multiplex_tick();
}
export function s4c_brocade_multiplex_tick() {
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
  let mode=s/3%3;
  a.text = (mode==0?"S ":mode==1?"M ":"H ")+pad(mode==0?s:mode==1?m:h,2);
  d.text = pad(h,2)+":"+pad(m,2)+":"+pad(s,2);
}
