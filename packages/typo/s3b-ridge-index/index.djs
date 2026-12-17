// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 8500;
let ages = 0;

export function s3b_ridge_index_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_ridge_index_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_ridge_index_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let u=(ph+324-i*30)%360;
    let p=clamp((125-abs(u-116))/19,0,6);
    let y=p>=4?5:p;
    letters[i].y=oy[i]-y;
    letters[i].color=y>3?#f4e7ae:y>1?#b1c797:#9aaba4;
    letters[i].alpha=y>=2?255:218;

    i++;
  }
}
