// fx/s3d-contact-sheet · Lumix geometric instruments, edition D.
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
  clear(#0e1115);
  let card = W / 4;
  let y = H / 3;
  let h = H / 3;
  let i = 0;
  while (i < 3) {
    let x = W / 12 + i * W * 5 / 18;
    let spin = (ph + i * 80) % 256;
    fill(x,y,card,h,#2b3543);
    fill(x + 2,y + 2,max(2,card - 4),max(2,h - 4),#0e1115);
    let start = x + 3 + spin * max(2,card - 10) / 256;
    fill(start,y + 4,5,max(2,h - 8),#475f73);
    fill(x,y + h - 2,card,2,spin < 80 ? #e6bd75 : #77a4a2);
    fill(x + card / 6,y - 3,card / 3,2,#77a4a2);
    i++;
  }
}
