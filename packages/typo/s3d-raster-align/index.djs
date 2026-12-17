// typo/s3d-raster-align · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_raster_align_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_raster_align_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_raster_align_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let cell = i * 256 / max(1,used);
    let delta = (p + 256 - cell) % 256;
    let lift = delta < 38 ? strength * (38 - delta) / 38 : 0;
    items[i].y = oy[i] - lift;
    items[i].color = delta < 30 ? #ffcc89 : #d4e2d1;
    items[i].alpha = delta < 15 ? 188 : 255;
    i++;
  }
}
