// fx/s3b-wind-map 0.1.0: Four wind streamlines bend around a fixed mountain block and carry short directional marks.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 8700;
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
  return i == 0 ? #121c32 : i == 1 ? #2d4662 : i == 2 ? #4d6880 : i == 3 ? #76a5ae : #d6dbbc;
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
  clear(#121c32);
  let i=0;
  while(i<32){
    let x=muldiv(i,W,32);let w=muldiv(i+1,W,32)-x;
    let a=max(0,8-abs(i-15));
    if(a>0){box(x,H/2+3-a,w,a+3,1);box(x,H/2+2-a,w,1,2);}
    let line=0;
    while(line<4){
      let y=H/3+line*5-a/2+tri(phi+i*13+line*63)/67;
      if(line>1){y+=a;}
      let active=(phi+360-i*10+line*40)%360;
      box(x,y,w,active<90?2:1,active<49?4:active<144?3:1);
      line++;
    }
    i++;
  }
}
