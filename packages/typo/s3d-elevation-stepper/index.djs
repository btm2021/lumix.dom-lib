// typo/s3d-elevation-stepper · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_elevation_stepper_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_elevation_stepper_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_elevation_stepper_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let z = (i + p / 32) % 4;
    let height = z < 2 ? z : 3 - z;
    let offset = (height * 2 - 1) * strength / 2;
    items[i].y = oy[i] - offset;
    items[i].x = ox[i] + (i % 3 - 1) * offset / 2;
    items[i].color = height > 0 ? #ffffb1 : #dfecd8;
    i++;
  }
}
