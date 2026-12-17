// bg/s4b-albedo-bands 0.1.0: A muted depth-layer gradient changes by offset reflective bands rather than global brightness.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 15200;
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
  return i == 0 ? #181e34 : i == 1 ? #2e3348 : i == 2 ? #515362 : i == 3 ? #726f73 : #a19989;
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
  let j=0;
  while(j<10){
    let y=muldiv(j,H,10);let h=max(1,muldiv(j+1,H,10)-y);
    let i=0;
    while(i<14){
      let x=muldiv(i,W,14);let w=muldiv(i+1,W,14)-x;
      let bias=abs(j-5);let p=tri(phi+i*46-j*86);
      let q=p>130&&bias>2?3:p>58||bias>1?1:0;
      box(x,y,w,h,q);
      if((j+2*i)%5==0&&p<70){box(x,y+1,w,1,bias>2?4:2);}
      i++;
    }
    j++;
  }
}
