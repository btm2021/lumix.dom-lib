// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 11100;
let ages = 0;
let ghosts: el[16];
let countGhost = 0;

export function s3b_watermark_echo_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}
export function s3b_watermark_echo_ghost(e: el) {
  if (countGhost < 16) { ghosts[countGhost] = e; countGhost++; }
}

export function s3b_watermark_echo_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_watermark_echo_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let p=(ph+48*i)%360;
    let h=(180-abs(p-180))/47;
    letters[i].y=oy[i]-h/2;
    letters[i].color=p<90?#def5d5:#e6e7bd;
    if(i<countGhost){ghosts[i].y=oy[i]+4+h;ghosts[i].x=ox[i]+h/2;ghosts[i].alpha=clamp(172-h*29,44,180);}

    i++;
  }
}
