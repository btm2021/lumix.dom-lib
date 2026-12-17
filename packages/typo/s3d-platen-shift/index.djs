// typo/s3d-platen-shift · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_platen_shift_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_platen_shift_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_platen_shift_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let slot = i % 3 - 1;
    let block = clamp(i / 3,0,5);
    let c = (p + block * 63) % 256;
    let g = min(c,255 - c) * strength / 128;
    items[i].x = ox[i] + slot * g;
    items[i].y = oy[i] - (slot == 0 ? g / 2 : 0);
    items[i].color = slot == 0 ? #efc987 : #e8e8ee;
    items[i].alpha = 255 - abs(slot) * g * 45 / strength;
    i++;
  }
}
