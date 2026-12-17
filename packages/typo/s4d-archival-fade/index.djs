// typo/s4d-archival-fade · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_archival_fade_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_archival_fade_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_archival_fade_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let leading=p*(used+3)/256;
    let delta=abs(i+1-leading);
    let glow=clamp(4-delta,0,4);
    items[i].alpha=104+37*glow;
    items[i].color=glow>=3 ? #ffe1a0 : #e8eee5;
    i++;
  }
}
