// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 12200;
let ages = 0;

export function s4b_ebb_snapback_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_ebb_snapback_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_ebb_snapback_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+360-i*31)%360;
 let kick=p<110?min(5,p/22):p<258?max(0,6-(p-110)/24):0;
 let sign=i<num/2?-1:1;
 letters[i].x=ox[i]+kick*sign;
 letters[i].y=oy[i]+(kick%2==0?0:2);
 letters[i].alpha=255-kick*8;letters[i].color=kick>2?#94d9ee:#d5ead0;

    i++;
  }
}
