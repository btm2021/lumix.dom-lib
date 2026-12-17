// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 9300;
let ages = 0;

export function s3b_drift_register_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_drift_register_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_drift_register_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let stage=i%3;let k=(ph+stage*31)%360;
    let shift=k<258?abs(k%104-52)/14:0;
    letters[i].x=ox[i]+(stage==1?-shift:shift);
    letters[i].y=oy[i]+(stage==0?shift/2:0);
    letters[i].color=stage==1&&shift>0?#f6bb79:#ffe6bb;
    letters[i].alpha=shift>1?221:255;

    i++;
  }
}
