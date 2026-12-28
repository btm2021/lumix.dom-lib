// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 9800;
let ages = 0;

export function s3b_compass_quartets_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_compass_quartets_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_compass_quartets_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let q=(ph+i*16+90*(i%4))%360;let dir=q/90;
    let p=q%90;let d=(45-abs(p-45))/10;
    letters[i].x=ox[i]+(dir==1?d:dir==3?-d:0);
    letters[i].y=oy[i]+(dir==0?-d:dir==2?d:0);
    letters[i].color=dir==0?#c1e7f4:dir==1?#ebca87:dir==2?#dda19d:#b8e2a8;

    i++;
  }
}
