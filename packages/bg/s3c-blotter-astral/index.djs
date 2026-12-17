// bg/s3c-blotter-astral · Giấy thấm ánh sao
let W = 192;
let H = 64;
let palette = 3;
let period = 11000;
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

export function paint() {
  if (W < 64 || H < 32) { return; }
  clear(base());
  let rx=5+tri(0)/8;
  for (i in 0..4) {
    let x=rx+i*5;
    box(x,4+i*2,10,3,dim());
    box(W-x-10,H-7-i*2,10,3,ink());
  }
  for (i in 0..12) {
    let x=(i*61+11)%W;let y=4+(i*17)%max(14,H-8);
    if (y < H/3 || y > H*2/3) { box(x,y,2,2,tri(i*7)>34?shade():dim()); }
  }
}
