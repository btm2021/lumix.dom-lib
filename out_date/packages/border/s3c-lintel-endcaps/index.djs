// border/s3c-lintel-endcaps · Viền dầm chốt hai đầu
let W = 192;
let H = 64;
let palette = 1;
let period = 9400;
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
  let a=6+tri(0)/6;
  let b=6+tri(26)/6;
  pair(2,2,W-4,1,dim());
  pair(a,0,a,2,accent());pair(a+2,2,a-2,2,shine());
  pair(W-2*b,0,b,2,accent());pair(W-2*b,2,b-2,2,shine());
  ends(0,5,2,min(H/3,a),ink()); ends(0,H-17,2,min(H/3,b),accent());
}
