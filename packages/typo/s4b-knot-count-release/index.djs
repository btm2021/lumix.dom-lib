// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 10500;
let ages = 0;

export function s4b_knot_count_release_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_knot_count_release_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_knot_count_release_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+57*(i/2))%360;
 let closev=p<95?p/23:p<211?4:max(0,(317-p)/24);
 letters[i].x=ox[i]+(i%2==0?closev:-closev);
 letters[i].y=oy[i]+(p<150?closev/2:-closev/2);
 letters[i].color=p<180?#d9c7ab:p<275?#95d9dd:#ece2c3;

    i++;
  }
}
