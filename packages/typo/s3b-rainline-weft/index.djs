// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 8200;
let ages = 0;

export function s3b_rainline_weft_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_rainline_weft_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_rainline_weft_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let k=(ph+i*19)%360;
    let cl=clamp((220-k)/20,0,6);
    let tilt=i%2==0?-1:1;
    letters[i].x=ox[i]+tilt*cl/2;
    letters[i].y=oy[i]+tilt*cl;
    letters[i].alpha=cl>4?174:255;
    letters[i].color=i%2==0?#eac98d:#fde7bf;

    i++;
  }
}
