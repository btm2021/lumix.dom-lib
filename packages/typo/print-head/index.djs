// typo/print-head 0.1.0: a head prints the text row by row (live clip_h in steps), hold, the sheet feeds out (clip_y).
// Contract: printhead_add(text), printhead_head(rect), printhead_setup(...), printhead_step(dt).

let tx: el[1];
let hd: el[1];
let has = 0;
let by = 0;
let bh = 1;
let hy = 0;
let t = 0;
let per = 5600;
let rw = 2;
let tk = 60;

export function printhead_add(e: el) { tx[0] = e; by = e.y; bh = e.h; has |= 1; }
export function printhead_head(e: el) { hd[0] = e; hy = e.y; has |= 2; }

function paint() {
  if ((has & 1) == 0) { return; }
  let tprint = (bh + rw - 1) / rw * tk;
  let tfeed = 500;
  let printed = bh;
  let cut = 0;
  let a = 0;
  if (t < tprint) { printed = min(bh, (t / tk + 1) * rw); a = 255; }
  else if (t > per - tfeed) { cut = muldiv(bh, t - per + tfeed, tfeed); }
  tx[0].clip_y = cut;
  tx[0].clip_h = printed - cut;
  if ((has & 2) != 0) {
    hd[0].y = hy + printed;
    hd[0].alpha = a;
  }
}

/** period: ms of one cycle; rows: rows printed per tick; tick: ms between ticks. */
export function printhead_setup(period: time, rows: int, tick: time) {
  per = clamp(int(period), 3000, 16000);
  rw = clamp(rows, 1, 6);
  tk = clamp(int(tick), 20, 400);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function printhead_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
