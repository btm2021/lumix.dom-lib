// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 7900;
let ages = 0;

export function s3b_leaf_rustle_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_leaf_rustle_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_leaf_rustle_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let k=(ph+i*41)%360;
    let swing=k<255?int(sin(fix(k*2))*4):0;
    let v=i%2==0?swing:-swing;
    letters[i].x=ox[i]+v;
    letters[i].y=oy[i]+abs(v)/2;
    letters[i].color=v>0?#ffd584:v<0?#ea9b78:#e8cc92;

    i++;
  }
}
