// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 12000;
let ages = 0;

export function s4b_sediment_steps_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_sediment_steps_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_sediment_steps_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let q=(ph+(i/2)*30)%360;
 let grav=min(5,(180-abs(q-180))/30);
 letters[i].y=oy[i]+grav;
 letters[i].alpha=248-grav*13;
 letters[i].color=q<180?#cbaf98:i%2==0?#d9c9bd:#ecb985;

    i++;
  }
}
