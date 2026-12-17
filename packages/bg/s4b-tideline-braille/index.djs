// bg/s4b-tideline-braille 0.1.0: Sparse raised map points emerge according to two moving tide fronts under a low-contrast display.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 16400;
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
  return i == 0 ? #222235 : i == 1 ? #3f3547 : i == 2 ? #5b4a59 : i == 3 ? #816669 : #b5947c;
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
  clear(#222235);
  let j=0;
  while(j<8){
    let y=muldiv(j*2+1,H,16);
    let i=0;
    while(i<19){
      let x=muldiv(2*i+1,W,38);
      let t=tri(i*18+j*67+phi);let u=tri(i*31-j*43+360-phi);
      if(t<u){box(x,y,i%3==0?3:2,2,(t<67&&u>116)?3:2);}
      else{box(x,y,1,1,1);}
      if((i+j)%4==0&&u<57){box(x,y+2,2,1,4);}
      i++;
    }
    j++;
  }
}
