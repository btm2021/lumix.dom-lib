// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 11900;
let ages = 0;
let ghosts: el[16];
let countGhost = 0;

export function s4b_estuary_echo_lanes_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}
export function s4b_estuary_echo_lanes_ghost(e: el) {
  if (countGhost < 16) { ghosts[countGhost] = e; countGhost++; }
}

export function s4b_estuary_echo_lanes_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_estuary_echo_lanes_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+i*47)%360;let d=(180-abs(p-180))/47;
 letters[i].y=oy[i]+(d==2?1:0);letters[i].color=#eddfb8;
 if(i<countGhost){let v=i<num/2?-d:d;ghosts[i].x=ox[i]+v;ghosts[i].y=oy[i]+5+d;ghosts[i].alpha=max(64,185-d*31);}

    i++;
  }
}
