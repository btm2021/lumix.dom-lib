// typo/s4d-reading-beacon · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_reading_beacon_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_reading_beacon_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_reading_beacon_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let head=p*max(1,used)/256;
    let d=abs(i-head);
    let allowance=max(1,strength/3);
    items[i].alpha=d<=allowance ? 255 : (d==allowance+1 ? 184 : 142);
    items[i].color=d==0 ? #f8bd8d : #eff0e6;
    i++;
  }
}
