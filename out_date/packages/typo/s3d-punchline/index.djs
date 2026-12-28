// typo/s3d-punchline · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_punchline_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_punchline_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_punchline_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let q = (p + 256 - i * 18 % 256) % 256;
    let push = 0;
    if (q < 24) { push = q * strength / 24; }
    else if (q < 40) { push = strength; }
    else if (q < 62) { push = strength * (62 - q) / 22; }
    else if (q < 72) { push = -strength / 3; }
    items[i].y = oy[i] + push;
    items[i].color = q >= 24 && q < 52 ? #ffba89 : #efe4cd;
    i++;
  }
}
