// typo/s4d-film-runout · Lumix gallery and cinema collection, edition D.
let items: el[18];
let ox: int[18];
let oy: int[18];
let used = 0;
let tm = 0;
let duration = 5600;
let strength = 6;

export function s4d_film_runout_add(e: el) {
  if (used >= 18) { return; }
  items[used] = e;
  ox[used] = e.x;
  oy[used] = e.y;
  used++;
}

export function s4d_film_runout_setup(periodIn: time, strengthIn: int) {
  duration = clamp(int(periodIn), 2600, 14000);
  strength = clamp(strengthIn, 2, 10);
  tm = 0;
}

export function s4d_film_runout_step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % duration;
  let p = tm * 256 / duration;
  let i = 0;
  while (i < used) {
    let k=(p+256-20*i)%256;
    let d=0;
    if(k<30){d=k*strength/30;}
    else if(k<60){d=(60-k)*strength/30;}
    else if(k<86){d=-strength/4;}
    items[i].y=oy[i]-d;
    items[i].x=ox[i]+d/3;
    items[i].color=k<60 ? #f9c690 : #ede5e8;
    i++;
  }
}
