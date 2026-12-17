// typo/s3d-counterweight · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_counterweight_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_counterweight_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_counterweight_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let edge = max(1,used - 1);
    let swing = int(sin(fix(p * 360 / 256)) * strength);
    let h = swing * (2 * i - edge) / edge;
    items[i].y = oy[i] + h;
    items[i].x = ox[i] + h / 4;
    items[i].color = h < -strength / 2 ? #f9d682 : #e7eed7;
    i++;
  }
}
