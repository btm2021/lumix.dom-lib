// clock/s4c-silk-roman-hour · Giờ La Mã trên lụa
import { clock, date, weekday } from "sys/util";
let a: el = none;
let d: el = none;
let hold = -2;
let sample = -1;
let roman: str(4) = "";
export function s4c_silk_roman_hour_setup(e: el, detail: el) {
  a=e;
  d=detail;
  sample=-1;
  hold=-2;
  s4c_silk_roman_hour_tick();
}
export function s4c_silk_roman_hour_test_sample(c: int) {
  sample=clamp(c,-1,86399);
  hold=-2;
  s4c_silk_roman_hour_tick();
}
export function s4c_silk_roman_hour_tick() {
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
  let x=h%12;
  roman = x==0?"XII":x==1?"I":x==2?"II":x==3?"III":x==4?"IV":x==5?"V":x==6?"VI":x==7?"VII":x==8?"VIII":x==9?"IX":x==10?"X":"XI";
  a.text = roman + ":" + pad(m,2);
  d.text = (h<12?"AM ":"PM ") + pad(s,2) + " GIAY";
}
