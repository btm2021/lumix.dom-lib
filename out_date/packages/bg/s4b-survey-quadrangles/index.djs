// bg/s4b-survey-quadrangles 0.1.0: Subtle cadastral quadrangles slide their highlights along corridor-like gaps in a dark chart.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 14300;
export function setup(w: int, h: int, period: int) {
  W = max(16, w);
  H = max(16, h);
  cycle = clamp(period, 3600, 24000);
  age = 0;
  phi = 0;
}
export function step(dt: time) {
  age = (age + clamp(int(dt), 0, 100)) % cycle;
  phi = muldiv(age, 360, cycle);
}
function tone(i: int): color {
  return i == 0 ? #0d203b : i == 1 ? #182c52 : i == 2 ? #305274 : i == 3 ? #4e7691 : #76a1b0;
}
function box(x: int, y: int, w: int, h: int, shade: int) {
  let a = clamp(x, 0, W); let b = clamp(y, 0, H);
  let c = clamp(x + w, 0, W); let d = clamp(y + h, 0, H);
  if (a < c && b < d) { fill(a, b, c - a, d - b, tone(shade)); }
}
function ridge(s: int, u: int, d: int, width: int, thick: int, shade: int) {
  let L = s % 2 == 0 ? W : H;
  let a = max(0, u); let b = min(L, u + width);
  let lo = clamp(d, 0, 8); let hi = clamp(d + thick, 0, 8);
  if (hi <= lo || b <= a) { return; }
  let n = b - a; let t = hi - lo; let col = tone(shade);
  if (s == 0) { fill(a, lo, n, t, col); }
  else if (s == 1) { fill(W - hi, a, t, n, col); }
  else if (s == 2) { fill(W - b, H - hi, n, t, col); }
  else { fill(lo, H - b, t, n, col); }
}
function tri(deg: int): int {
  let p = deg % 360;
  if (p < 0) { p += 360; }
  return 180 - abs(p - 180);
}


export function paint() {
  clear(#0d203b);
  let j=0;
  while(j<6){
    let y=muldiv(j,H,6);let h=muldiv(j+1,H,6)-y;
    let i=0;
    while(i<14){
      let x=muldiv(i,W,14);let w=muldiv(i+1,W,14)-x;
      let d=(i*7+j*13)%3+1;
      let b=(phi+i*27+j*55)%360;
      box(x+d,y+1,w-d-1,h-2,j%2==0?1:2);
      if(b<86){box(x+d,y,w-d,h/5,3);}
      if(b<47&&j%2==0){box(x+d,y+1,1,h-2,4);}
      i++;
    }
    j++;
  }
}
