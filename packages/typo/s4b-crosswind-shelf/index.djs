// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 10400;
let ages = 0;

export function s4b_crosswind_shelf_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_crosswind_shelf_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_crosswind_shelf_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let group=(ph/180)%2;let p=ph%180;
 let d=(90-abs(p-90))/13;
 let shift=(i%2==group?d:0)*(group==0?1:-1);
 letters[i].x=ox[i]+shift;letters[i].y=oy[i]+abs(shift)/3;
 letters[i].alpha=shift==0?255:221;
 letters[i].color=group==0?#dbebaf:#a2d1ec;

    i++;
  }
}
