// typo/s4d-annotation-lift · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_annotation_lift_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_annotation_lift_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_annotation_lift_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let edge=min(i,used-1-i);
    let t=(p+256-edge*18)%256;
    let n=t<86 ? min(t,86-t)*strength/43 : 0;
    items[i].y=oy[i]-n;
    items[i].color=n>strength/2 ? #ead2a0 : #e3efeb;
    items[i].alpha=n==0 ? 220 : 255;
    i++;
  }
}
