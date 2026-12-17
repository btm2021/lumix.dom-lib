// typo/s4d-programme-shuffle · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_programme_shuffle_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_programme_shuffle_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_programme_shuffle_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let group=clamp(i/3,0,5);
    let a=(p+group*57)%256;
    let depth=min(a,255-a)*strength/128;
    items[i].y=oy[i]+(group%2==0 ? -depth : depth);
    items[i].alpha=255-depth*75/strength;
    items[i].color=a>92 && a<166 ? #ffd3a0 : #f5e6ed;
    i++;
  }
}
