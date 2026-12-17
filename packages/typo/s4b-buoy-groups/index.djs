// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 8700;
let ages = 0;

export function s4b_buoy_groups_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_buoy_groups_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_buoy_groups_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+(i/2)*47)%360;let u=p<170?min(5,p/34):max(0,(302-p)/26);
 letters[i].y=oy[i]-u;letters[i].alpha=255-u*5;letters[i].color=u>=4?#aaf4ee:u>=2?#aec9f0:#e3e5b6;

    i++;
  }
}
