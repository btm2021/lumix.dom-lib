// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 9600;
let ages = 0;

export function s4b_sonar_sweepback_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_sonar_sweepback_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_sonar_sweepback_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let forward=muldiv(ph,num,360);
 let echo=num-1-muldiv((ph+103)%360,num,360);
 let lit=abs(i-forward);
 letters[i].y=oy[i]+(lit==0?-3:i==echo?3:0);
 letters[i].color=lit==0?#dcfff7:lit<2?#94bbeb:i==echo?#e9bb77:#9ab7ba;
 letters[i].alpha=lit<2||i==echo?255:209;

    i++;
  }
}
