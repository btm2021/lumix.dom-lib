// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 9800;
let ages = 0;

export function s4b_river_joins_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_river_joins_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_river_joins_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=ph<170?min(7,(170-ph)/22):ph>279?min(7,(ph-279)/12):0;
 let sign=i<num/2?-1:1;
 letters[i].y=oy[i]+sign*p;letters[i].x=ox[i]+(ph>136&&ph<255?(ph-136)/30:0);
 letters[i].color=p>3?(sign<0?#8bd6d6:#bfd6ff):#e9e4b7;

    i++;
  }
}
