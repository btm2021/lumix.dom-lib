// border/s3c-pediment-meters · Viền thước đầu hồi
let W = 192;
let H = 64;
let palette = 0;
let period = 8300;
let ticks = 0;
let phase = 0;

export function setup(w: int, h: int, p: int, ms: int) {
  W = w;
  H = h;
  palette = clamp(p,0,3);
  period = clamp(ms,4000,15000);
  ticks = 0;
  phase = 0;
}
export function step(dt: time) {
  ticks = (ticks + clamp(int(dt),0,100)) % period;
  phase = muldiv(ticks,96,period);
}
function tri(o: int): int { return 48 - abs((phase + o) % 96 - 48); }
function base(): color { return palette == 0 ? #0a0b10 : palette == 1 ? #0d100d : palette == 2 ? #090e18 : #130c18; }
function dim(): color { return palette == 0 ? #211c25 : palette == 1 ? #242914 : palette == 2 ? #17293b : #30223e; }
function ink(): color { return palette == 0 ? #44404b : palette == 1 ? #3f5234 : palette == 2 ? #284460 : #463359; }
function accent(): color { return palette == 0 ? #c69766 : palette == 1 ? #bc8751 : palette == 2 ? #58a2c7 : #a77cb9; }
function shine(): color { return palette == 0 ? #f1c490 : palette == 1 ? #f1c87d : palette == 2 ? #a4d8ec : #edb9e7; }
function shade(): color { return palette == 0 ? #44404b : palette == 1 ? #3f5234 : palette == 2 ? #284460 : #463359; }
function box(x: int, y: int, w: int, h: int, c: color) {
  let a=max(0,x); let b=max(0,y);
  let z=min(W,x+w); let v=min(H,y+h);
  if (z > a && v > b) { fill(a,b,z-a,v-b,c); }
}
function pair(x: int,y: int,w: int,h: int,c: color) {
  let a=max(0,y); let b=min(8,y+h);
  if (b > a) { box(x,a,w,b-a,c); box(x,H-b,w,b-a,c); }
}
function contra(x: int,y: int,w: int,h: int,c: color) {
  let a=max(0,y); let b=min(8,y+h);
  if (b > a) { box(x,a,w,b-a,c); box(W-x-w,H-b,w,b-a,c); }
}
function ends(x: int,y: int,w: int,h: int,c: color) {
  let a=max(0,x); let b=min(8,x+w);
  if (b > a) { box(a,y,b-a,h,c); box(W-b,y,b-a,h,c); }
}

export function paint() {
  if (W < 64 || H < 32) { return; }
  clear(#000000);
  let w=W/6;
  pair(0,6,W,1,dim());
  for (i in 0..6) {
    let b=i*w+2;let n=1+tri(i*10)/13;
    for (j in 0..4) {
      let h=1+min(j,3-j)+n;
      pair(b+j*(w-4)/4,6-h,max(2,(w-5)/5),h,j==1?shine():accent());
    }
  }
}
