// border/s3d-terminal-cut · Lumix geometric instruments, edition D.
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
  clear(#0a0e14);
  let i = 0;
  while (i < 8) {
    fill(2 + i,10 - i,2,2,#315569);
    fill(W - 4 - i,10 - i,2,2,#315569);
    fill(2 + i,H - 12 + i,2,2,#315569);
    fill(W - 4 - i,H - 12 + i,2,2,#315569);
    i++;
  }
  fill(10,3,W - 20,2,#1a303d);
  fill(10,H - 5,W - 20,2,#1a303d);
  fill(2,12,3,H - 24,#559491);
  fill(W - 5,12,3,H - 24,#559491);
  let span = min(ph,255 - ph) * W / 256;
  fill(12,3,span + 5,3,#cbdd9a);
  fill(W - span - 17,H - 6,span + 5,3,#cbdd9a);
}
