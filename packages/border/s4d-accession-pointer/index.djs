// border/s4d-accession-pointer · Lumix gallery and cinema collection, edition D.
let W = 192;
    let H = 64;
    let cycle = 5600;
    let clockMs = 0;
    let ph = 0;

    export function setup(w: int, h: int, periodIn: time) {
      W = max(16, w);
      H = max(12, h);
      cycle = clamp(int(periodIn), 2400, 12000);
      clockMs = 0;
      ph = 0;
    }

    export function step(dt: time) {
      clockMs = (clockMs + clamp(int(dt), 0, 100)) % cycle;
      ph = clockMs * 256 / cycle;
    }

export function paint() {
  clear(#101715);
  let slide=min(ph,255-ph)*(W-22)/128;
  fill(6,3,W-12,1,#2c4238);fill(6,H-4,W-12,1,#2c4238);
  fill(7+slide,2,9,4,#e1d297);fill(W-16-slide,H-6,9,4,#8aaa84);
  fill(4,6,2,10,#4b6856);fill(W-6,H-16,2,10,#4b6856);
  fill(6,9,8,2,#8aaa84);fill(W-14,H-11,8,2,#8aaa84);
}
