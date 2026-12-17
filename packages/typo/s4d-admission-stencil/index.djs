// typo/s4d-admission-stencil · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_admission_stencil_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_admission_stencil_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_admission_stencil_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let edge=min(i,used-1-i);
    let limit=min(p,255-p)*max(1,(used+1)/2)/128;
    let on=limit>=edge;
    items[i].alpha=on ? 255 : 101;
    items[i].color=limit==edge ? #ffd095 : #dbe8e3;
    i++;
  }
}
