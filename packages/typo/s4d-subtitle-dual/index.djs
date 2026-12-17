// typo/s4d-subtitle-dual · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_subtitle_dual_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_subtitle_dual_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_subtitle_dual_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let side=i<used/2 ? -1 : 1;
    let a=p*360/256;
    let d=int(sin(fix(a))*strength);
    items[i].y=oy[i]+side*d;
    items[i].x=ox[i]+side*abs(d)/3;
    items[i].color=abs(d)>strength/2 ? #e6c495 : #e8eced;
    i++;
  }
}
