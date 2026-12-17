// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_teams = 5;
let cfg_bias = 0;

export function s4b_berth_roster_setup(e: el, teams: int, bias: int) {
  te = e;
  cfg_teams = clamp(teams, 2, 8);
  cfg_bias = clamp(bias, 0, 7);
  last = -2;
}
export function s4b_berth_roster_bind(e: el) {
  de = e;
  last = -2;
}

function daysBefore(m: int, y: int): int {
  let v=(367*m-362)/12;
  if(m>2){v-=y%4==0&&(y%100!=0||y%400==0)?1:2;}
  return v;
}
function ordinal(d: int): int {
  let y=d/10000;let m=d/100%100;
  if(y<1||m<1||m>12){return -1;}
  return daysBefore(m,y)+d%100;
}
function dayNumber(d: int): int {
  let y=d/10000;let v=ordinal(d);
  let prior=y-1;
  if(v<0){return -1;}
  return prior*365+prior/4-prior/100+prior/400+v;
}

export function s4b_berth_roster_tick() {
  let c = clock();
  let d = date();
  if (c == last && d == prevDay) { return; }
  last = c;
  prevDay = d;
  if (c < 0 || c >= 86400) {
    if (te != none) { te.text = "--:--:--"; }
    if (de != none) { de.text = "--"; }
    return;
  }
  valid = pad(c / 3600, 2) + sep + pad(c / 60 % 60, 2) + sep + pad(c % 60, 2);

 let day=dayNumber(d);
 aux=day<0?"--":"NHOM "+str((day+cfg_bias)%cfg_teams+1)+"/"+str(cfg_teams);

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
