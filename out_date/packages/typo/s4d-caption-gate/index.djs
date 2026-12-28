// typo/s4d-caption-gate · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_caption_gate_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_caption_gate_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_caption_gate_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let pivot=max(1,used/2);
    let side=i<pivot ? -1 : 1;
    let d=p<64 ? (64-p)*strength/64 : (p>210 ? (p-210)*strength/45 : 0);
    items[i].x=ox[i]+side*d;
    items[i].alpha=255-d*65/strength;
    items[i].color=p>=64 && p<90 ? #e8b989 : #e2eced;
    i++;
  }
}
