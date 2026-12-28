// typo/viewfinder 0.1.0: a frame (four thin rects, their x/y/w/h live) opens from the centre; the text shows through its
// window (live clip, both axes); focus blink, fade, close. Contract: viewfinder_add(text), viewfinder_frame(t, b, l, r).

let tx: el[1];
let fr: el[4];
let has = 0;
let bx = 0;
let by = 0;
let bw = 1;
let bh = 1;
let t = 0;
let per = 6000;
let pd = 3;

export function viewfinder_add(e: el) { tx[0] = e; bx = e.x; by = e.y; bw = e.w; bh = e.h; has |= 1; }
export function viewfinder_frame(top: el, bottom: el, left: el, right: el) {
  fr[0] = top; fr[1] = bottom; fr[2] = left; fr[3] = right; has |= 2;
}

function smooth(u: int): int {
  let v = clamp(u, 0, 1000);
  return muldiv(muldiv(v, v, 1000), 3000 - 2 * v, 1000);
}

function paint() {
  if ((has & 1) == 0) { return; }
  let open = 700;
  let close = 600;
  let g = 1000;                          // 0 = a point at the centre, 1000 = the whole box
  if (t < open) { g = smooth(muldiv(t, 1000, open)); }
  else if (t > per - close) { g = 1000 - smooth(muldiv(t - per + close, 1000, close)); }
  let hw = muldiv(bw / 2 - 2 * pd, g, 1000);
  let hh = muldiv(bh / 2, g, 1000);
  let cx = bw / 2;
  let cy = bh / 2;
  tx[0].clip_x = cx - hw;
  tx[0].clip_w = 2 * hw;
  tx[0].clip_y = cy - hh;
  tx[0].clip_h = 2 * hh;
  if ((has & 2) == 0) { return; }
  let a = 255;                           // frame: on while opening, two focus blinks, fade; on again to close
  let k = t - open;
  if (k >= 0 && t <= per - close - 300) {
    if (k < 160 || (k >= 300 && k < 460)) { a = 255; } else if (k < 300) { a = 40; }
    else { a = max(0, 255 - muldiv(k - 460, 255, 500)); }
  } else if (t > per - close - 300 && t <= per - close) { a = muldiv(t - (per - close - 300), 255, 300); }
  let x0 = bx + cx - hw - pd;
  let x1 = bx + cx + hw + pd;
  let y0 = by + cy - hh - pd;
  let y1 = by + cy + hh + pd;
  fr[0].x = x0; fr[0].y = y0; fr[0].w = x1 - x0 + 1; fr[0].h = 1;
  fr[1].x = x0; fr[1].y = y1; fr[1].w = x1 - x0 + 1; fr[1].h = 1;
  fr[2].x = x0; fr[2].y = y0; fr[2].w = 1; fr[2].h = y1 - y0 + 1;
  fr[3].x = x1; fr[3].y = y0; fr[3].w = 1; fr[3].h = y1 - y0 + 1;
  let i = 0;
  while (i < 4) { fr[i].alpha = a; i++; }
}

/** period: ms of one cycle; gap: px between the window and its frame. */
export function viewfinder_setup(period: time, gap: int) {
  per = clamp(int(period), 3000, 16000);
  pd = clamp(gap, 0, 12);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function viewfinder_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
