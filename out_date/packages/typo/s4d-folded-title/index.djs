// typo/s4d-folded-title · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_folded_title_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_folded_title_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_folded_title_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let edge=max(1,used-1);
    let center=i*2-edge;
    let q=min(p,255-p);
    let m=center*strength*q/(edge*128);
    items[i].x=ox[i]+m;
    items[i].alpha=255-abs(m)*50/strength;
    items[i].color=abs(m)>=strength-2 ? #ebc782 : #e6eef0;
    i++;
  }
}
