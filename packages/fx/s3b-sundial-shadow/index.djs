// fx/s3b-sundial-shadow 0.1.0: A gnomon shadow rotates over a dial of hour marks, a looped visual effect rather than a wall clock.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 10600;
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
  return i == 0 ? #10192a : i == 1 ? #36434d : i == 2 ? #776e58 : i == 3 ? #b49a5a : #ebd38d;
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


function disk(x: int, y: int, r: int, c: int) {
  let j = -r;
  while (j <= r) {
    let h = max(0, r - muldiv(j,j,max(1,r)));
    box(x-h,y+j,2*h+1,1,c);
    j++;
  }
}

export function paint() {
  clear(#10192a);
  let x=W/2;let y=H/2;let r=clamp(H/2-5,5,27);
  disk(x,y,r,1);disk(x,y,r-2,2);
  let i=0;
  while(i<12){
    let a=i*30;let u=int(cos(fix(a))*(r-4));let v=int(sin(fix(a))*(r-4));
    box(x+u-1,y+v-1,i%3==0?4:2,i%3==0?4:2,4);
    i++;
  }
  let q=(phi+64)%360;
  let j=0;
  while(j<r-1){
    let ux=int(cos(fix(q))*j);let vy=int(sin(fix(q))*j);
    box(x+ux-1,y+vy-1,3,3,0);
    j++;
  }
  box(x-1,y-7,2,8,3);box(x-2,y-2,4,4,4);
}
