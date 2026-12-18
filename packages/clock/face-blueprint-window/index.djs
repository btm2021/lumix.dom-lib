// Mặt số ô cửa bản vẽ / Hình học và kiến trúc
import {clock} from "sys/util";
let ww=64;
let hh=64;
let cx=32;
let cy=32;
let rad=29;
let secIndex=-1;
let injected=-1;
let hourD: fix=0.0;
let minuteD: fix=0.0;
let secondD: fix=0.0;
let display: el=none;
let digitalLast=-2;

export function face_blueprint_window_setup(e: el) {
  display=e;digitalLast=-2;face_blueprint_window_tick();
}
export function face_blueprint_window_tick() {
  if(display==none){return;}
  let s=clock();
  if(s==digitalLast){return;}
  digitalLast=s;
  if(s<0){display.text="--:--";return;}
  display.text=pad(s/3600,2)+":"+pad(s/60%60,2)+":"+pad(s%60,2);
}
export function face_blueprint_window_face_setup(w: int,h: int) {
  ww=max(1,w);hh=max(1,h);cx=ww/2;cy=hh/2;
  rad=max(4,min(ww,hh)/2-3);
  secIndex=-2;injected=-1;
  face_blueprint_window_face_tick();
}
export function face_blueprint_window_face_sample(s: int) {
  injected=clamp(s,-1,86399);secIndex=-2;face_blueprint_window_face_tick();
}
export function face_blueprint_window_face_tick() {
  let nowSec=injected>=0?injected:clock();
  if(nowSec==secIndex){return;}
  secIndex=nowSec;
  if(nowSec<0){return;}
  let h=nowSec/3600%12;
  let m=nowSec/60%60;
  let s=nowSec%60;
  hourD=fix(h*30)+fix(m)/2+fix(s)/120;
  minuteD=fix(m*6)+fix(s)/10;
  secondD=fix(s*6);
}
function snap(x: fix): int { return x<0.0 ? int(x-0.5):int(x+0.5); }
function X(r: int,a: fix): int { return cx+snap(fix(r)*sin(a)); }
function Y(r: int,a: fix): int { return cy-snap(fix(r)*cos(a)); }
function rr(n: int): int { return muldiv(rad,n,100); }
function box(x: int,y: int,w: int,h: int,c: color) {
  let a=max(0,x);let b=max(0,y);let z=min(ww,x+w);let v=min(hh,y+h);
  if(z>a&&v>b){fill(a,b,z-a,v-b,c);}
}
function point(x: int,y: int,size: int,c: color) {
  box(x-size/2,y-size/2,size,size,c);
}
function segment(x: int,y: int,z: int,v: int,size: int,c: color) {
  let dx=abs(z-x);let dy=-abs(v-y);let sx=x<z?1:-1;let sy=y<v?1:-1;
  let err=dx+dy;
  let p=x;let q=y;
  while(true){
    point(p,q,size,c);
    if(p==z&&q==v){break;}
    let zz=err*2;
    if(zz>=dy){err+=dy;p+=sx;}
    if(zz<=dx){err+=dx;q+=sy;}
  }
}
function spoke(inside: int,outside: int,a: fix,size: int,c: color) {
  segment(X(inside,a),Y(inside,a),X(outside,a),Y(outside,a),size,c);
}
function mark(n: int,d: int,size: int,c: color) {
  let a=fix(d);point(X(rr(n),a),Y(rr(n),a),size,c);
}
function tick(i: int,l: int,r: int,size: int,c: color) {
  spoke(rr(l),rr(r),fix(i*30),size,c);
}
function stack(n: int,d: int,c: color) {
  let a=fix(d);point(X(rr(n),a),Y(rr(n),a),2,c);
}
function arc(start: int,countN: int,step: int,pr: int,size: int,c: color) {
  let q=0;
  while(q<countN){
    mark(pr,(start+q*step)%360,size,c);q++;
  }
}
function base(): color { return #0b1421; }
function panel(): color { return #172a43; }
function dark(): color { return #365571; }
function muted(): color { return #85afce; }
function bright(): color { return #dcecff; }
function red(): color { return #f19e62; }
function hi(): color { return #74cef3; }
function dial() {
let a=rr(97);let b=rr(68);for(j in 0..4){let sx=j%2==0?-1:1;let sy=j<2?-1:1;segment(cx+a*sx,cy+a*sy,cx+b*sx,cy+a*sy,1,muted());segment(cx+a*sx,cy+a*sy,cx+a*sx,cy+b*sy,1,muted());segment(cx+a*sx,cy+a*sy,cx+b*sx,cy+b*sy,1,dark());}for(i in 0..12){mark(90,i*30,i%3==0?3:2,i%3==0?bright():hi());}
}
function hands() {
  spoke(0,rr(52),hourD,3,hi());spoke(rr(22),rr(38),hourD,2,bright());
  spoke(0,rr(76),minuteD,2,bright());
  spoke(0,rr(85),secondD,1,red());
  point(cx,cy,3,bright());stack(89,int(secondD),hi());
}
export function face_blueprint_window_face_paint() {
  clear(base());
  dial();
  if(secIndex>=0){hands();}
  else{point(cx,cy,3,muted());}
}
