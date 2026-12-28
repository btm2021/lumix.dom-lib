// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 11800;
let ages = 0;

export function s3b_estuary_recede_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_estuary_recede_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_estuary_recede_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let a=ph<180?i:num-1-i;
    let k=(ph%180-a*9+180)%180;
    let decay=k<110?max(0,k-19)/15:0;
    let low=(i+ph/180)%2==0;
    letters[i].alpha=low?255-decay*12:255;
    letters[i].y=oy[i]+(low?decay:0);
    letters[i].color=low?#86c4dc:#e3ead5;

    i++;
  }
}
