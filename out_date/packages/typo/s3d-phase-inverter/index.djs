// typo/s3d-phase-inverter · Lumix geometric instruments, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s3d_phase_inverter_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s3d_phase_inverter_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s3d_phase_inverter_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let angle = (p * 360 / 256 + 77 * i) % 360;
    let sx = int(cos(fix(angle)) * (strength / 2));
    let sy = int(sin(fix(angle)) * strength);
    let invert = i % 2 == 0 ? 1 : -1;
    items[i].x = ox[i] + sx;
    items[i].y = oy[i] + invert * sy;
    items[i].color = abs(sy) > strength / 2 ? #fabf89 : #eadff3;
    i++;
  }
}
