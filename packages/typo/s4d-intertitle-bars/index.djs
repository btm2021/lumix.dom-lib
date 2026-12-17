// typo/s4d-intertitle-bars · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_intertitle_bars_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_intertitle_bars_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_intertitle_bars_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let a=(p*360/256+(i%2)*180+i*13)%360;
    let u=int(sin(fix(a))*strength);
    items[i].y=oy[i]-u;
    items[i].color=i%2==0 && u>=2 ? #ffd9a6 : #e8e6ef;
    items[i].alpha=210+abs(u)*45/strength;
    i++;
  }
}
