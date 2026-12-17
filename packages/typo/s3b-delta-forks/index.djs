// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 9800;
let ages = 0;

export function s3b_delta_forks_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_delta_forks_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_delta_forks_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let k=(ph+43*(i/2)+16*(i%2))%360;
    let d=max(0,(145-abs(k-144))/24);
    letters[i].y=oy[i]+(i%2==0?d:-d);
    letters[i].x=ox[i]+(i<num/2?-d/2:d/2);
    letters[i].color=d>3?(i%2==0?#9df3d5:#c3e1fa):#ebd4a6;

    i++;
  }
}
