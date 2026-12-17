// typo/s4d-credit-elevator · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_credit_elevator_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_credit_elevator_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_credit_elevator_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let pair=clamp(i/2,0,8);
    let d=(p+pair*44)%256;
    let gx=d<30 ? d*strength/30 : (d<85 ? strength : (d<117 ? (117-d)*strength/32 : 0));
    items[i].y=oy[i]-gx;
    items[i].x=ox[i]+(i%2==0 ? gx/4 : -gx/4);
    items[i].color=d>=30 && d<85 ? #f6cda7 : #ece6ee;
    i++;
  }
}
