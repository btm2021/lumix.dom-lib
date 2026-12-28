// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 11700;
let ages = 0;

export function s4b_low_tide_cells_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s4b_low_tide_cells_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s4b_low_tide_cells_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

 let a=(ph+i*37)%360;
 letters[i].y=oy[i]+(a<90?a/42:0);
 letters[i].alpha=a<95?170:a<170?245:255;
 letters[i].color=a<95?#abbda9:a<170?#adf1cc:#e0e1bf;

    i++;
  }
}
