// typo/s4a-sprung-stencil · A restrained stencil shake shrinks away from the hinge as the row seats.
let ITEMS: el[20];
let XS: int[20];
let YS: int[20];
let N = 0;
let ACC: color = #ffdbbf;
let BASEV: color = #ad5149;
let E = 0;
let PH = 0;
let T = 7000;
function sw(a: int, b: int): int {
  return int(sin(fix((a+720)%360))*b);
}
export function s4a_sprung_stencil_add(e: el) {
  if(N >= 20) { return; }
  ITEMSV(e);
}
function ITEMSV(e: el) {
  ITEMS[N] = e;
  XS[N] = e.x;
  YS[N] = e.y;
  N++;
}
function render() {
  if(N==0) { return; }
  let n = N;
  let q = PH;
  let i = 0;
  while(i<n) {
    let xx=0; let yy=0; let aa=255; let glow=105;
    let r=(q+i*17)%1000; let v=clamp(700-r,0,700); yy=sw(r*720/1000,i+2)*v/1250; xx=sw(r*360/1000,4)*v/700; glow=v/3;
    ITEMS[i].x = XS[i]+xx;
    ITEMS[i].y = YS[i]+yy;
    ITEMS[i].alpha = clamp(aa,0,255);
    ITEMS[i].color = mix(BASEV,ACC,fix(clamp(glow,0,255))/255);
    i++;
  }
}
export function s4a_sprung_stencil_setup(basev: color, accentv: color, timev: time) {
  BASEV = basev;
  ACC = accentv;
  T = clamp(int(timev),4000,12000);
  E = 0;
  PH = 0;
  render();
}
export function s4a_sprung_stencil_step(dt: time) {
  E = (E + clamp(int(dt),0,100)) % T;
  let p = muldiv(E,1000,T);
  if (p / 8 != PH / 8) {
    PH = p;
    render();
  }
}
