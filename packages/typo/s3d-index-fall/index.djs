// typo/s3d-index-fall · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_index_fall_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_index_fall_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_index_fall_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let q = p - 18 * i;
    let h = q < 0 ? -strength : (q < 30 ? -strength * (30 - q) / 30 : 0);
    if (p > 216) { h = -(p - 216) * strength / 39; }
    items[i].y = oy[i] + h;
    items[i].alpha = q >= 0 ? 255 : 168;
    items[i].color = q >= 0 && q < 22 ? #ffe18b : #f5e9d2;
    i++;
  }
}
