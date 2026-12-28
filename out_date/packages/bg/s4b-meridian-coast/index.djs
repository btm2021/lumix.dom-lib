// bg/s4b-meridian-coast 0.1.0: An orthographic graticule passes beneath a fixed stepped coastline and changes meridian curvature.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12900;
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
  let row=0;
  while(row<12){
    let y=muldiv(row,H,12);let h=muldiv(row+1,H,12)-y;
    let c=W/3+tri(row*43+45)/7;
    box(0,y,c,h,1);box(c-2,y,2,h,2);
    let i=0;
    while(i<8){
      let q=tri(phi+row*20+i*14);
      let x=muldiv(i,W,8)+q/21;
      if(x>c){box(x,y,1,h,i%2==0?2:3);}
      i++;
    }
    if(row%3==0){box(c+2,y,W-c-2,1,2);}
    row++;
  }
}
