// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 12400;
let ages = 0;

export function s4b_channel_insets_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_channel_insets_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_channel_insets_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let d=min(i,num-1-i);let p=(ph+d*62)%360;let a=clamp((140-abs(p-180))/38-d/2,0,4);
 letters[i].x=ox[i]+(i<num/2?a:-a);letters[i].y=oy[i]+(i%2==0?a/2:0);
 letters[i].color=a>=2?#a4dec8:#ded8ae;

    i++;
  }
}
