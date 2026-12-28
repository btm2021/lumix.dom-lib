// border/s3d-gate-lock · Lumix geometric instruments, edition D.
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
  clear(#0d111a);
  let m = min(ph,255 - ph);
  let gap = 4 + m * W / 500;
  let tall = 4 + m * H / 580;
  fill(6,3,W - 12,1,#24354e); fill(6,H - 4,W - 12,1,#24354e);
  fill(3,3,1,H - 6,#24354e); fill(W - 4,3,1,H - 6,#24354e);
  let cx = W / 2;
  let cy = H / 2;
  fill(cx - gap - 8,3,9,5,#4d6888); fill(cx + gap,3,9,5,#77a4b2);
  fill(cx - gap - 8,H - 8,9,5,#77a4b2); fill(cx + gap,H - 8,9,5,#4d6888);
  fill(3,cy - tall - 5,6,6,#e4c47f); fill(W - 9,cy - tall - 5,6,6,#77a4b2);
  fill(3,cy + tall,6,6,#77a4b2); fill(W - 9,cy + tall,6,6,#e4c47f);
}
