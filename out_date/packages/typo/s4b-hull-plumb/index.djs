// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 10800;
let ages = 0;

export function s4b_hull_plumb_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_hull_plumb_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_hull_plumb_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+30*i)%360;let d=int(sin(fix(p))*3);let v=int(cos(fix(p))*3);
 letters[i].x=ox[i]+(i%2==0?d:-d);letters[i].y=oy[i]+v;
 letters[i].color=v<0?#c4e9f7:v>0?#d3c8eb:#e9e2cc;

    i++;
  }
}
