// fx/cavity-pop 0.1.1: A pan of round cavities on glowing coals; discs puff up one by one with an ease-out and a small bounce (opaque canvas, runs on the card)
// Khuôn lỗ tròn phồng từng ô. Place the canvas behind text; the pan is dark, so it reads on any scene background.
export enum Tint { dough, pandan, taro }

let W = 96;
let H = 44;
let NC = 6;
let NR = 2;
let T = 0;
let cycle = 5000;
let gap = 120;
let lead = 200;
let elapsed = 0;

// Filled disc by scan lines (one fill per row).
function disc(x: int, y: int, r: int, c: color) {
  let a = r;
  let b = 0;
  while (b <= r) {
    while (a * a + b * b > r * r + r / 2) { a--; }
    fill(x - a, y + b, 2 * a + 1, 1, c);
    if (b > 0) { fill(x - a, y - b, 2 * a + 1, 1, c); }
    b++;
  }
}

/** Radius of the rising disc at age a ms: ease-out growth over 350 ms, then a 2 px bounce. */
function radius(a: int, full: int): int {
  if (a < 0) { return 0; }
  if (a < 350) {
    let v = 1000 - a * 1000 / 350;
    let e = 1000 - v * v / 1000 * v / 1000;
    return 1 + (full - 1) * e / 1000;
  }
  let b = a - 350;
  if (b < 90) { return full + 2 * b / 90; }
  if (b < 240) { return full + 2 * (240 - b) / 150; }
  return full;
}

/** Size in px; grid cols x rows (cols*rows <= 24), filled column by column; period and gap in ms; tint; clock offset in ms. */
export function setup(w: int, h: int, cols: int, rows: int, period: int, gapms: int, tintv: int, offset: int) {
  W = max(8, w);
  H = max(8, h);
  NC = clamp(cols, 1, 12);
  NR = clamp(rows, 1, 4);
  if (NC * NR > 24) { NR = 24 / NC; }
  cycle = clamp(period, 2000, 14000);
  gap = clamp(gapms, 40, 300);
  T = clamp(tintv, 0, 2);
  elapsed = clamp(offset, 0, 13999) % cycle;
}

/** Advance on the app clock, ignoring stalls beyond 100 ms. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  elapsed = (elapsed + d) % cycle;
}

/** Draw one frame: coal bed, clay cavities, rising discs. */
export function paint() {
  fill(0, 0, W, H, #2b1008);
  // Warm dark base so the pan is never pure black. Coals glow along the bottom edge and between the cavities, flickering out of step.
  let tick = elapsed / 160;
  let ch = (H - 4) / NR;
  let cw = W / NC;
  for (k in 0..40) {
    let m = (tick + k * 3) % 6;
    let cc = m < 2 ? #c8420e : (m < 4 ? #7c1d06 : #ff8a1c);
    let px = (k * 41 + 13) % W;
    let py = (k * 23 + 5) % H;
    fill(px, py, 2, 1, cc);
    if (k < 24) { fill(k * W / 24, H - 3, W / 24 + 1, 3, cc); }
  }
  let rad = max(3, min(cw, ch) / 2 - 1);
  let hot = #ff6a1a;
  let warm = #ffa23a;
  let gold = #e8bf70;
  let base = T == 0 ? #fff1d0 : (T == 1 ? #dcf7ae : #ecd2ff);
  let yolk = T == 0 ? #ffa800 : (T == 1 ? #ffc933 : #ffd23a);
  let remain = cycle - elapsed;
  for (i in 0..24) {
    if (i < NC * NR) {
      let c = i / NR;
      let r = i % NR;
      let cx = c * cw + cw / 2;
      let cy = r * ch + ch / 2 + 1;
      disc(cx, cy, rad, #6e3512);
      disc(cx, cy, rad - 1, #1d0b05);
      let age = elapsed - lead - i * gap;
      let q = radius(age, rad - 1);
      if (remain < 260) { q = q * remain / 260; }
      if (q >= 1) {
        let rim = age < 260 ? hot : (age < 800 ? warm : gold);
        disc(cx, cy, q, rim);
        if (q > 2) { disc(cx, cy, q - 1, base); }
        if (q >= 4 && age > 200) { disc(cx, cy, max(1, q / 3), yolk); }
      }
    }
  }
}
