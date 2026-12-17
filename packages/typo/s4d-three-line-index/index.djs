// typo/s4d-three-line-index · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_three_line_index_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_three_line_index_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_three_line_index_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let phase=p/21;
    let lev=(phase+i*2)%3;
    let dy=(lev-1)*strength/2;
    items[i].y=oy[i]+dy;
    items[i].color=lev==2 ? #ffdfa2 : #e5eddf;
    items[i].alpha=lev==0 ? 190 : 255;
    i++;
  }
}
