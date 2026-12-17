// typo/s3d-timing-offset · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_timing_offset_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_timing_offset_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_timing_offset_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let angle = (p * 360 / 256 + i * 28) % 360;
    let move = int(sin(fix(angle)) * max(1,strength / 3));
    let polarity = i % 2 == 0 ? 1 : -1;
    items[i].x = ox[i] + move * polarity;
    items[i].y = oy[i] + move;
    items[i].alpha = 218 + abs(move) * 37 / strength;
    items[i].color = move > 0 ? #ffc68c : #edf0f8;
    i++;
  }
}
