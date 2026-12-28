let ww = 78; let hh = 64; let wx = 38; let wy = 25; let wr = 18;
let wt = 0; let wms = 0;
export function wheel_setup(w: int, h: int, cx: int, cy: int, r: int, tint: int) {
  ww = w; hh = h; wx = cx; wy = cy; wr = clamp(r, 10, 40); wt = clamp(tint, 0, 2); wms = 0;
}
export function setup(w: int, h: int, tint: int) {
  let r = clamp(min(w,h)/2-13,10,20);
  wheel_setup(w,h,w/2,r+5,r,tint);
}
export function step(dt: time) { wms = (wms+clamp(int(dt),0,100))%30000; }
function ring(rx: int, ry: int, rad: int, ink: color) {
  let a = rad; let b = 0; let e = 1-rad;
  while (a >= b) {
    pixel(rx+a,ry+b,ink); pixel(rx+a,ry-b,ink); pixel(rx-a,ry+b,ink); pixel(rx-a,ry-b,ink);
    pixel(rx+b,ry+a,ink); pixel(rx+b,ry-a,ink); pixel(rx-b,ry+a,ink); pixel(rx-b,ry-a,ink);
    b++;
    if (e < 0) { e += b*2+1; } else { a--; e += (b-a)*2+1; }
  }
}
function eased(p: int): int {
  let u = clamp(p,0,256);
  return u*u*(768-u*2)/65536;
}
export function wheel_paint(t: int) {
  let ink = wt == 0 ? #aad0dd : (wt == 1 ? #edd2a2 : #afdcd2);
  let tire = wt == 0 ? #51687b : (wt == 1 ? #71634f : #436964);
  let frame = wt == 0 ? #4d6474 : (wt == 1 ? #6d5e45 : #4c6960);
  fill(0,0,ww,hh,wt == 0 ? #101c27 : (wt == 1 ? #241c18 : #0c2420));
  let k = wy+wr+10;
  fill(wx-wr+2,k,wr*2-3,3,frame);
  fill(wx-2,wy+3,4,wr+8,frame);
  fill(wx-wr+4,k+3,8,1,#263747); fill(wx+wr-11,k+3,8,1,#263747);
  let base = wx;
  if (t >= 24500 && t < 26800) { base = wx + (ww-wx+wr+2)*eased((t-24500)*256/2300)/256; }
  if (t >= 26800 && t < 29000) { base = wx - (wx+wr+2)*(256-eased((t-26800)*256/2200))/256; }
  let phase = t >= 29000 ? 0 : (t >= 26800 ? ((t-26800)*360/2200)%360 : (t%1500)*360/1500);
  let amp = 4;
  if (t >= 8000 && t < 26800) { amp = max(0,4-2*((t-8000)/1500)); }
  let outer = base + int(sin(fix(phase))*amp);
  if (base >= 0-wr && base < ww+wr) {
    ring(outer,wy,wr,tire);
    ring(outer,wy,wr-1,ink);
    ring(outer,wy,wr-2,#3d5665);
    for (sp in 0..11) {
      let angle = (phase + sp*30)%360;
      let vx = int(cos(fix(angle))*(wr-3));
      let vy = int(sin(fix(angle))*(wr-3));
      for (dist in 2..17) {
        pixel(base+(outer-base+vx)*dist/17,wy+vy*dist/17,sp%3 == 0 ? ink : #7899a8);
      }
    }
    fill(base-2,wy-2,5,5,#223843); fill(base-1,wy-1,3,3,ink);
    let stemx = outer+int(cos(fix(phase))*(wr-4));
    let stemy = wy+int(sin(fix(phase))*(wr-4));
    fill(stemx,stemy,2,2,#f0a948);
  }
  fill(wx-wr-7,wy-2,6,5,frame); fill(wx+wr+2,wy-2,6,5,frame);
  fill(wx-wr-5,wy,6,2,#f0aa4b); fill(wx+wr,wy,6,2,#f0aa4b);
}
export function paint() { wheel_paint(wms); }
