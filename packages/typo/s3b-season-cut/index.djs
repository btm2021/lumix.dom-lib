// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 10200;
let ages = 0;

export function s3b_season_cut_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_season_cut_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_season_cut_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let q=(ph+i/2*37)%360;
    let stage=q/90;
    let jump=(q%90<22)&&(i%2==stage%2);
    letters[i].y=oy[i]+(jump?3:0);
    letters[i].alpha=jump?255:212;
    letters[i].color=stage==0?#a4eaaa:stage==1?#f7cf78:stage==2?#eca786:#aed3f4;

    i++;
  }
}
