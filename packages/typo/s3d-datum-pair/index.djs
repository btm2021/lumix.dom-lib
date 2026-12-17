// typo/s3d-datum-pair · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_datum_pair_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_datum_pair_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_datum_pair_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let half = used / 2;
    let sign = i < half ? -1 : 1;
    let t = min(p,255 - p);
    let move = t * strength / 128;
    items[i].x = ox[i] + sign * move;
    items[i].y = oy[i] + sign * move / 2;
    items[i].alpha = 255 - move * 45 / strength;
    items[i].color = abs(i - half) <= 1 && t < 28 ? #f7cf83 : #e7e8de;
    i++;
  }
}
