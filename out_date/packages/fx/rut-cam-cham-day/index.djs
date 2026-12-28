let ww = 78; let hh = 64; let xx = 38; let yy = 25; let rr = 18; let ms = 0;
export function wrench_setup(w: int, h: int, cx: int, cy: int, r: int) {
  ww=w; hh=h; xx=cx; yy=cy; rr=clamp(r,10,40); ms=0;
}
export function setup(w: int, h: int) {
  let rad = clamp(min(w,h)/2-13,10,20);
  wrench_setup(w,h,w/2,rad+5,rad);
}
export function step(dt: time) { ms=(ms+clamp(int(dt),0,100))%30000; }
function ease(p: int): int {
  let u = clamp(p,0,256);
  return u*u*(768-2*u)/65536;
}
export function wrench_paint(t: int) {
  if (t < 6500 || t >= 14000) { return; }
  let x = xx+1;
  let y = yy+rr-2;
  if (t < 7100) { y += (256-ease((t-6500)*256/600))*8/256; }
  else if (t < 7350) { y += ease((t-7100)*256/250)*2/256; }
  else if (t < 7800) {
    let v = (t-7350)*256/450;
    y += (256-ease(v))*2/256;
    x -= (256-ease(v))*3/256;
  }
  if (t >= 12500) { y += ease((t-12500)*256/1500)*12/256; }
  fill(x-3,y,2,6,#9bb1b3); fill(x+2,y,2,6,#bed0cb);
  fill(x-3,y+4,7,3,#788b8e); fill(x-2,y+5,5,2,#e8d6a4);
  fill(x-1,y+7,5,3,#f5cc74); fill(x+1,y+9,5,3,#cf984f);
  fill(x+3,y+11,5,3,#b37a38); fill(x+5,y+13,4,2,#e2a656);
}
export function paint() {
  fill(0,0,ww,hh,#283442);
  fill(xx-14,yy+rr-3,28,2,#71848d);
  wrench_paint(ms);
}
