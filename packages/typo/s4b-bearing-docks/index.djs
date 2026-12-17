// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 9400;
let ages = 0;

export function s4b_bearing_docks_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_bearing_docks_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_bearing_docks_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+i*33)%360;let tickv=p<120?(p/30)%3:p<260?2:0;
 let dir=i<num/2?-1:1;letters[i].x=ox[i]+dir*tickv;letters[i].y=oy[i]+(tickv==2?2:0);
 letters[i].color=p>=260?#ffe3a7:p>=125?#accdf1:#d4f3e5;

    i++;
  }
}
