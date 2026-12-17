// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 10500;
let ages = 0;

export function s4b_vertical_profile_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_vertical_profile_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_vertical_profile_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+i*40)%360;let deep=i>=num/2;let lev=(p/(deep?51:68))%3;
 let d=lev*(deep?3:2);
 letters[i].y=oy[i]+(deep?d:-d);
 letters[i].color=lev==0?#f0dd9a:lev==1?#b1d9cb:#b7c8ed;

    i++;
  }
}
