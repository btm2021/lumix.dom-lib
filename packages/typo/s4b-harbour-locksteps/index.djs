// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 13100;
let ages = 0;

export function s4b_harbour_locksteps_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_harbour_locksteps_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_harbour_locksteps_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let q=(ph+i*19)%360;let turn=q<180;let d=(180-abs(q-180))/40;
 let center=abs(2*i-num+1)<=2;letters[i].x=ox[i]+(center?0:turn?d:-d);
 letters[i].alpha=center?255:215+d*8;letters[i].color=center?#e9efb6:turn?#80c9d0:#b4ccea;

    i++;
  }
}
