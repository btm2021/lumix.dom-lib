// Native DOM text element properties only; no font asset or shader.
let letters: el[16];
let ox: int[16];
let oy: int[16];
let num = 0;
let cycle = 9000;
let ages = 0;

export function s3b_ice_latch_add(e: el) {
  if (num >= 16) { return; }
  letters[num] = e; ox[num] = e.x; oy[num] = e.y; num++;
}

export function s3b_ice_latch_setup(period: int) {
  cycle = clamp(period, 2200, 14000);
  ages = 0;
}
export function s3b_ice_latch_step(dt: time) {
  ages = (ages + clamp(int(dt),0,100)) % cycle;
  let ph = muldiv(ages, 360, cycle);
  let i=0;
  while (i < num) {

    let k=(ph+i*29)%360;
    let d=k<105?min(6,k/17):k<234?6:max(0,(352-k)/21);
    letters[i].y=oy[i]-d;
    letters[i].color=k<105?#95d2ec:k<234?#e1f8fd:#ead7a8;
    letters[i].alpha=k>269?225:255;

    i++;
  }
}
