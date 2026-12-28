// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 11400;
let ages = 0;

export function s4b_frontier_waypoints_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_frontier_waypoints_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_frontier_waypoints_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let slotv=muldiv(ph,num,360);let prior=(slotv+num-1)%max(1,num);
 let active=i==slotv;let tail=i==prior;
 letters[i].y=oy[i]+(active?-4:tail?3:0);
 letters[i].x=ox[i]+(active?2:0);
 letters[i].color=active?#e7f7ac:tail?#b1bedb:#9cc9cf;
 letters[i].alpha=active?255:tail?226:243;

    i++;
  }
}
