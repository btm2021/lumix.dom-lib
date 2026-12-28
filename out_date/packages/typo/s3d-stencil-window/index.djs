// typo/s3d-stencil-window · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_stencil_window_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_stencil_window_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_stencil_window_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let head = p * (used + 3) / 256 - 1;
    let gap = abs(head - i);
    let cutoff = 1 + strength / 5;
    items[i].alpha = gap <= cutoff ? 255 : (gap == cutoff + 1 ? 190 : 126);
    items[i].color = gap == 0 ? #ffe0a3 : #e4ecd8;
    i++;
  }
}
