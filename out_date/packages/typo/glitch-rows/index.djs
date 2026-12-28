// typo/glitch-rows 0.1.0: bursts of horizontal tearing by row bands (warp rows "steps"), a colour ghost, then clean.
// Contract: glitchrows_add(e) (text with warp="rows steps L 0"), glitchrows_ghost(e) optional, glitchrows_setup(...), glitchrows_step(dt).

let tx: el[1];
let gh: el[1];
let has = 0;
let gx = 0;
let ev = 2600;
let tr = 6;
let bu = 360;
let t = 0;
let tk = 0;

export function glitchrows_add(e: el) { tx[0] = e; has |= 1; }
export function glitchrows_ghost(e: el) { gh[0] = e; gx = e.x; has |= 2; e.alpha = 0; }

function calm() {
  if ((has & 1) != 0) { tx[0].warp_amp = 0; }
  if ((has & 2) != 0) { gh[0].alpha = 0; gh[0].x = gx; }
}

/** every: ms between bursts (a little random); tear: px of the biggest slice shift; burst: ms a burst lasts. */
export function glitchrows_setup(every: time, tear: int, burst: time) {
  ev = clamp(int(every), 600, 20000);
  tr = clamp(tear, 1, 24);
  bu = clamp(int(burst), 100, 1500);
  t = 0;
  tk = 0;
  calm();
}

/** Advances by dt. Call from update(). */
export function glitchrows_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t += d;
  let start = ev - bu;
  if (t >= ev) { t = rand(ev / 4); calm(); return; }
  if (t < start) { return; }
  tk += d;
  if (tk < 48) { return; }                    // a new tear every ~3 frames
  tk = 0;
  let a = (1 + rand(tr)) * (rand(2) == 0 ? 1 : 0 - 1);
  if (rand(4) == 0) { a = 0; }
  if ((has & 1) != 0) {
    tx[0].warp_amp = a;
    tx[0].warp_phase = rand(256);
  }
  if ((has & 2) != 0) {
    gh[0].alpha = a == 0 ? 0 : 200;
    gh[0].x = gx + (rand(2) == 0 ? 2 : 0 - 2);
  }
}
