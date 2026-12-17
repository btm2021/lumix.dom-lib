// bg/s4b-eddy-streamlines 0.1.0: Bent streamlines circle paired quiet eddy centers, with low-strength stream tails behind.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 14500;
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
  return i == 0 ? #102037 : i == 1 ? #18374e : i == 2 ? #28546b : i == 3 ? #377c8b : #629fa3;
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
  clear(#102037);
  let i=0;
  while(i<27){
    let x=muldiv(i,W,27);let w=muldiv(i+1,W,27)-x;
    let c=abs(i%13-6);let dz=max(0,8-c*c/5);
    let j=0;
    while(j<5){
      let y=H/4+muldiv(j,H,9)+(j%2==0?dz:-dz);
      let k=(phi+i*39+j*57)%360;
      box(x,y,w,1,k<112?3:1);
      if(c<2&&k<55){box(x,y+1,w,1,4);}
      j++;
    }
    i++;
  }
}
