// fx/s3c-folio-page-peel · Bóc góc trang
let W = 192;
let H = 64;
let palette = 3;
let period = 8400;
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
  let k=4+tri(17)/5;
  for (i in 0..8) {
    let a=max(0,k*2-i*2);
    box(0,i*2,a,2,i%3==0?accent():dim());
    box(W-a,H-i*2-2,a,2,i%3==0?shine():dim());
  }
  box(k*2,2,4,2,shine());
}
