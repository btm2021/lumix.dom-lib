// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 11100;
let ages = 0;

export function s4b_wharf_lifts_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_wharf_lifts_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_wharf_lifts_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let p=(ph+46*(i/2))%360;
 let d=p<120?(p<50?0:3):p<211?6:p<318?3:0;
 letters[i].y=oy[i]+(i<num/2?-d:d/2);
 letters[i].x=ox[i]+(p>=211&&p<274?i%2*2:0);
 letters[i].color=d>=6?#cedf96:#d6e4d7;

    i++;
  }
}
