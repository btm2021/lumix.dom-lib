// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 10000;
let ages = 0;

export function s4b_fresnel_tiers_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_fresnel_tiers_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_fresnel_tiers_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let a=(ph+i*35)%360;let tier=a/90;
 letters[i].y=oy[i]+(tier==1?-2:tier==2?2:0);
 letters[i].color=tier==0?#c4d3e8:tier==1?#ebf3da:tier==2?#96bcce:#bf9f83;
 letters[i].alpha=tier>=2?209:255;

    i++;
  }
}
